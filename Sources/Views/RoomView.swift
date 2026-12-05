import SwiftUI
import Matrix
import CoreData

/// A view that shows the messages of a room.
struct RoomView: View {
    @Environment(MatrixController.self) private var matrix
    @ObservedObject var room: Room
    let transactionStore: TransactionStore

    /// A boolean indicating  whether `.onAppear` has been called.
    @State private var hasAppeared = false
    /// The id of the last message in the room. This is stored to determine whether new messages
    /// have been added to the the room from a sync operation or a back pagination.
    @State private var lastMessageID: String?
    @State private var messageForActions: Message?
    @State private var messageToReactTo: Message?
    /// Whether the newest message is on screen, used to avoid pulling the reader
    /// away from older messages when something new arrives.
    @State private var isAtBottom = true
    @State private var viewportHeight: CGFloat = 0
    /// How many messages have arrived since the reader scrolled away from the newest message.
    @State private var newMessageCount = 0

    @FetchRequest<Message> var messages: FetchedResults<Message>

    init(room: Room) {
        self.room = room
        _messages = FetchRequest(fetchRequest: room.messagesRequest, animation: .default)

        // observe outgoing transactions to display local echoes
        transactionStore = room.transactionStore
    }

    var body: some View {
        // show the name of the message sender when there are more than 2 people in the room
        let showSenders = room.joinedMemberCount > 2

        VStack(alignment: .leading, spacing: 0) {
            conversationHeader
                .padding(.horizontal, Theme.Metrics.gutter)
                .padding(.bottom, 6)

            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {

                    if room.hasMoreMessages {
                        Button { matrix.loadMoreMessages(in: room) } label: {
                            Label("Load earlier messages", systemImage: "arrow.up")
                                .font(Theme.Fonts.micro)
                                .foregroundStyle(Theme.Palette.secondaryText)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(Theme.Palette.surface, in: Capsule())
                                .overlay(Capsule().strokeBorder(Theme.Palette.stroke, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity)
                    }

                    // make sure to identify using the message otherwise image state is lost when new
                    // messages get added to the fetch results
                    ForEach(Array(messages.enumerated()), id: \.element) { index, message in
                        // figure out whether the sender's name is the same to avoid duplicate labels
                        let previousMessage = messages.indices.contains(index - 1) ? messages[index - 1] : nil
                        let senderHasChanged = previousMessage?.sender != message.sender
                        let isCurrentUser = message.sender?.id == matrix.userID

                        // draw a marker when the conversation moves to a new day
                        if let date = message.date, startsNewDay(date: date, at: index) {
                            DateSeparator(date: date)
                        }

                        // hide the message if it has been redacted
                        if !message.isRedacted {
                            MessageView(message: message,
                                        showSender: showSenders ? senderHasChanged : false,
                                        isCurrentUser: isCurrentUser)
                            .id(message.id)     // give the view its message's id for programatic scrolling
                            .onTapGesture(count: 2) { messageToReactTo = message }
                            .onLongPressGesture { messageForActions = message }
                            .transition(.move(edge: .bottom))
                        } else {
                            removedMessagePlaceholder
                                .id(message.id) // give the view it's message's id for programatic scrolling
                        }
                    }

                    // show a local echo for outgoing messages
                    ForEach(transactionStore.messages) { transaction in
                        MessageAligner(isCurrentUser: true) {
                            MessageTransactionView(transaction: transaction)
                        }
                    }

                    // zero-height marker at the end of the conversation, read to find out
                    // whether the newest message is on screen
                    Color.clear
                        .frame(height: 1)
                        .background {
                            GeometryReader { geometry in
                                Color.clear.preference(key: ScrollBottomKey.self,
                                                       value: geometry.frame(in: .named(ScrollSpace.name)).maxY)
                            }
                        }
                }
                .padding(.horizontal, Theme.Metrics.gutter)
                .padding(.bottom, 8)
            }
            // fade the top edge so a message cut off by the header dissolves into the
            // canvas instead of ending in a hard horizontal slice
            .mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: 10)
                    Color.black
                }
            }
            .overlay(alignment: .bottom) {
                if newMessageCount > 0 {
                    newMessagesButton(reader)
                        .padding(.bottom, 6)
                }
            }
            .coordinateSpace(name: ScrollSpace.name)
            .background {
                GeometryReader { geometry in
                    Color.clear.preference(key: ViewportHeightKey.self, value: geometry.size.height)
                }
            }
            .onPreferenceChange(ScrollBottomKey.self) { bottomEdge in
                let atBottom = bottomEdge <= viewportHeight + 8
                isAtBottom = atBottom

                // scrolling back down counts as catching up with the new messages,
                // and the newest message is now on screen so it can be marked read
                if atBottom, newMessageCount > 0 {
                    newMessageCount = 0
                    markRoomAsRead()
                }
            }
            .onPreferenceChange(ViewportHeightKey.self) { viewportHeight = $0 }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                guard !hasAppeared else { return }

                // update the last message id and display the last message
                lastMessageID = messages.last?.id
                isAtBottom = true
                newMessageCount = 0
                reader.scrollTo(lastMessageID, anchor: .bottom)

                // mark the last message in the room as read
                markRoomAsRead()

                // prevent the closure from running after the reaction sheet has been shown
                hasAppeared = true
            }
            .onReceive(messages.publisher) { _ in
                // if a more recent message has been added, show that message
                if messages.last?.id != lastMessageID {
                    // only follow new messages when the newest message is already on screen
                    // and nothing is waiting in the capsule, so a reader further back isn't
                    // pulled away mid-conversation
                    let shouldScroll = isAtBottom && newMessageCount == 0
                    let arrived = messagesArrivedSinceLastSeen()
                    lastMessageID = messages.last?.id

                    if shouldScroll, let lastMessageID {
                        withAnimation {
                            newMessageCount = 0
                            reader.scrollTo(lastMessageID, anchor: .bottom)
                        }

                        // the newest message is on screen, so it can be marked read
                        markRoomAsRead()
                    } else {
                        // leave the unread state alone until the reader catches up or jumps
                        withAnimation { newMessageCount += arrived }
                    }
                } else if isAtBottom, newMessageCount == 0 {
                    // an edit to the newest message while it is on screen
                    markRoomAsRead()
                }
            }
            .sheet(item: $messageForActions) { message in
                MessageActionsView(message: message, room: room)
            }
            .sheet(item: $messageToReactTo) { message in
                ReactionPicker(message: message, room: room)
            }
            }

            MessageComposer(room: room)
                .padding(.horizontal, Theme.Metrics.gutter)
                .padding(.top, 6)
                .padding(.bottom, 14)
        }
        // extend past the device's bottom inset and sit 14pt off the physical edge:
        // the empty band becomes conversation, and the bar clears the rounded corners
        // the way the system's own Messages composer does
        .ignoresSafeArea(.container, edges: .bottom)
        .wristlineBackground()
    }

    /// The room's name and size, drawn in the conversation rather than in a navigation
    /// title so that messages never scroll into it.
    private var conversationHeader: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(room.name ?? room.generateName(for: matrix.userID))
                .font(Theme.Fonts.title)
                .foregroundStyle(.primary)
                .lineLimit(1)

            if room.joinedMemberCount > 1 {
                MicroLabel("\(room.joinedMemberCount) members")
            }
        }
        .padding(.bottom, 2)
    }

    private var removedMessagePlaceholder: some View {
        HStack(spacing: 3) {
            Image(systemName: "trash")
                .font(.system(size: 8, weight: .semibold))
            Text("MESSAGE REMOVED")
                .font(Theme.Fonts.label)
                .tracking(0.9)
        }
        .foregroundStyle(Theme.Palette.tertiaryText)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.Palette.surface.opacity(0.7), in: Capsule())
        .frame(maxWidth: .infinity)
    }

    /// Whether a message is the first one sent on its calendar day.
    private func startsNewDay(date: Date, at index: Int) -> Bool {
        guard index > 0, let previousDate = messages[index - 1].date else { return true }
        return !Calendar.current.isDate(date, inSameDayAs: previousDate)
    }

    /// How many messages have been added after the last one the reader acknowledged.
    private func messagesArrivedSinceLastSeen() -> Int {
        guard let lastMessageID,
              let index = messages.firstIndex(where: { $0.id == lastMessageID })
        else { return 0 }
        return max(0, messages.count - index - 1)
    }

    /// Scrolls to the newest message and hides the new message button.
    private func jumpToLatest(_ reader: ScrollViewProxy) {
        newMessageCount = 0
        guard let lastMessageID = messages.last?.id else { return }
        withAnimation { reader.scrollTo(lastMessageID, anchor: .bottom) }

        // tapping the capsule is an explicit acknowledgement of the new messages
        markRoomAsRead()
    }

    /// A small capsule shown when messages arrive while the reader is further back.
    private func newMessagesButton(_ reader: ScrollViewProxy) -> some View {
        Button {
            jumpToLatest(reader)
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "arrow.down")
                    .font(.system(size: 9, weight: .bold))
                Text(newMessageCount == 1 ? "1 new message" : "\(newMessageCount) new messages")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .lineLimit(1)
            }
            .foregroundStyle(Theme.Palette.onAccent)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(Theme.Palette.accent, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(newMessageCount == 1 ? "1 new message, jump to latest" : "\(newMessageCount) new messages, jump to latest")
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    /// Sends a read receipt for the last message in the room when the room has an unread count.
    func markRoomAsRead() {
        guard room.unreadCount > 0, let lastMessage = room.lastMessage else { return }
        matrix.sendReadReceipt(for: lastMessage, in: room)
    }
}

private enum ScrollSpace {
    static let name = "room-conversation"
}

/// A quiet label that separates the messages of one day from the next.
private struct DateSeparator: View {
    let date: Date

    var body: some View {
        MicroLabel(date.daySeparatorString)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
    }
}

/// The y position of a marker at the end of the conversation, in the scroll view's space.
private struct ScrollBottomKey: PreferenceKey {
    static var defaultValue: CGFloat = .greatestFiniteMagnitude
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = min(value, nextValue()) }
}

private struct ViewportHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

struct RoomView_Previews: PreviewProvider {
    static let matrix = MatrixController.preview

    static var previews: some View {
        NavigationStack {
            RoomView(room: matrix.dataController.room(id: "!test0:example.org")!)
                .environment(matrix)
                .environment(\.managedObjectContext, matrix.dataController.viewContext)
        }
    }
}
