import SwiftUI
import Matrix

/// A view that displays the contents of a message and it's sender, along with
/// any reactions and an indication of whether the message has been edited.
struct MessageView: View {
    @Environment(MatrixController.self) private var matrix

    @ObservedObject var message: Message
    @ObservedObject private var sender: Member    // observe the sender for updates to their display name

    let showSender: Bool
    let alignment: HorizontalAlignment
    let isCurrentUser: Bool

    init?(message: Message, showSender: Bool, isCurrentUser: Bool) {
        guard let sender = message.sender else { return nil }

        _message = ObservedObject(wrappedValue: message)
        _sender = ObservedObject(wrappedValue: sender)
        self.showSender = showSender
        self.alignment = isCurrentUser ? .trailing : .leading
        self.isCurrentUser = isCurrentUser
    }

    var senderName: some View {
        // show the sender's name or id if requested
        Text(sender.displayName ?? sender.id ?? "")
            .font(Theme.Fonts.micro)
            .foregroundStyle(Theme.Palette.secondaryText)
            .lineLimit(1)
            .truncationMode(.tail)
            .padding(.horizontal, 3)
    }

    @ViewBuilder
    var header: some View {
        VStack(alignment: alignment, spacing: 3) {
            message.replyQuote.map {
                MessageBubble(text: $0, isReply: true)
            }

            if showSender {
                senderName
            }
        }
    }

    var body: some View {
        // get the most recent edit and any reactions to the message
        let lastEdit = message.lastEdit
        let reactions = message.aggregatedReactions(for: matrix.userID ?? "")

        VStack(alignment: alignment, spacing: 0) {
            header

            MessageAligner(isCurrentUser: isCurrentUser) {
                if message.type == .image && message.mediaURL != nil {
                    ImageBubble(message: message)
                } else {
                    MessageBubble(text: lastEdit?.body ?? message.body ?? "",
                                  footnote: lastEdit.map { _ in "Edited" },     // indicate that the message has been edited
                                  isOutgoing: isCurrentUser,
                                  alignment: alignment)
                }
            }

            if !reactions.isEmpty {
                ReactionsView(reactions: reactions, alignment: alignment)
                    .padding(.top, 4)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct MessageView_Previews: PreviewProvider {
    static let matrix = MatrixController.preview

    static var previews: some View {
        ScrollView {
            VStack {
                MessageView(message: matrix.dataController.message(id: "0199-!test0:example.org")!,
                            showSender: true,
                            isCurrentUser: false)
                MessageView(message: matrix.dataController.message(id: "0199-!test0:example.org")!,
                            showSender: true,
                            isCurrentUser: true)
            }
            .environment(matrix)
            .wristlineBackground()
        }
    }
}
