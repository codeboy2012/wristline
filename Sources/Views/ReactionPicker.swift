import SwiftUI
import WatchKit

/// A sheet that asks what to do with a message before showing the relevant tool.
/// Long-pressing a message opens this at the action step, so replying is as obvious
/// as reacting rather than hidden beneath the emoji grid.
struct MessageActionsView: View {
    @Environment(\.dismiss) private var dismiss

    let message: Message
    let room: Room

    private enum Step {
        case actions, reply, react
    }

    @State private var step: Step = .actions

    private var previewText: String {
        message.lastEdit?.body ?? message.body ?? ""
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                switch step {
                case .actions:
                    actions
                case .reply:
                    reply
                case .react:
                    react
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 4)
        }
        .padding(.horizontal, 6)
        .wristlineBackground()
        .presentationBackground(Theme.Palette.background)
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: 8) {
            MicroLabel("Message")

            messagePreview

            Button {
                step = .reply
            } label: {
                Label("Reply", systemImage: "arrowshape.turn.up.left.fill")
            }
            .buttonStyle(SignalButtonStyle())

            Button {
                step = .react
            } label: {
                Label("React", systemImage: "face.smiling")
            }
            .buttonStyle(SignalButtonStyle(role: .quiet))
        }
    }

    private var reply: some View {
        VStack(alignment: .leading, spacing: 8) {
            stepHeader("Reply")
            messagePreview

            MessageComposer(room: room, messageToReplyTo: message) {
                dismiss()
            }
        }
    }

    private var react: some View {
        VStack(alignment: .leading, spacing: 8) {
            stepHeader("React")
            ReactionGrid(message: message, room: room) {
                dismiss()
            }
        }
    }

    /// The message being acted on, shown so the sheet makes sense without the conversation behind it.
    private var messagePreview: some View {
        VStack(alignment: .leading, spacing: 3) {
            if let sender = message.sender?.displayName ?? message.sender?.id {
                MicroLabel(sender)
            }

            Text(previewText)
                .font(Theme.Fonts.micro)
                .foregroundStyle(Theme.Palette.secondaryText)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Palette.surface.opacity(0.7),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Theme.Palette.accent.opacity(0.85))
                .frame(width: 2)
                .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    /// A title with a back button that returns to the action step.
    private func stepHeader(_ title: String) -> some View {
        HStack(spacing: 6) {
            Button {
                step = .actions
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.Palette.accent)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Theme.Palette.surface))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            MicroLabel(title)

            Spacer(minLength: 0)
        }
    }
}

/// A three column grid of reactions shared by the action sheet and the double-tap shortcut.
struct ReactionGrid: View {
    @Environment(MatrixController.self) private var matrix

    let message: Message
    let room: Room
    var onReact: () -> Void

    private static let emoji = ["👍", "👎", "😄", "😭", "❤️", "🤯"]

    var body: some View {
        LazyVGrid(columns: [GridItem(spacing: 5), GridItem(spacing: 5), GridItem(spacing: 5)], spacing: 5) {
            ForEach(Self.emoji, id: \.self) { reaction in
                let alreadySent = message.hasReaction(reaction, from: matrix.userID)

                Button { react(with: reaction) } label: {
                    Text(reaction)
                        .font(.system(size: 20))
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(alreadySent ? Theme.Palette.accent.opacity(0.22) : Theme.Palette.surface,
                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(alreadySent)
                .opacity(alreadySent ? 0.6 : 1)
                .accessibilityLabel(alreadySent ? "\(reaction), already sent" : reaction)
            }
        }
    }

    /// Reacts to the message and closes the sheet.
    func react(with reaction: String) {
        matrix.sendReaction(reaction, to: message, in: room)
        WKInterfaceDevice.current().play(.click)
        onReact()
    }
}

/// A reaction-only sheet used by the double-tap shortcut.
struct ReactionPicker: View {
    @Environment(\.dismiss) private var dismiss

    let message: Message
    let room: Room

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                MicroLabel("React")
                ReactionGrid(message: message, room: room) {
                    dismiss()
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 4)
        }
        .wristlineBackground()
        .presentationBackground(Theme.Palette.background)
    }
}

struct MessageActionsView_Previews: PreviewProvider {
    static let matrix = MatrixController.preview
    static let message = matrix.dataController.message(id: "0199-!test0:example.org")!

    static var previews: some View {
        MessageActionsView(message: message, room: message.room!)
            .environment(matrix)
    }
}

struct ReactionPicker_Previews: PreviewProvider {
    static let matrix = MatrixController.preview
    static let message = matrix.dataController.message(id: "0199-!test0:example.org")!

    static var previews: some View {
        ReactionPicker(message: message, room: message.room!)
            .environment(matrix)
            .previewDisplayName("View")

        Color.clear
            .sheet(isPresented: .constant(true)) {
                ReactionPicker(message: message, room: message.room!)
                    .environment(matrix)
            }
            .previewDisplayName("Sheet")
    }
}
