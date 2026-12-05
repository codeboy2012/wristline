import SwiftUI
import WatchKit

/// A view that displays a three column reaction picker with 6 emoji to choose from.
/// Tapping on one of the emoji will react to the supplied message.
struct ReactionPicker: View {
    @Environment(MatrixController.self) private var matrix
    @Environment(\.dismiss) private var dismiss

    let message: Message
    let room: Room

    private let emoji = ["👍", "👎", "😄", "😭", "❤️", "🤯"]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(spacing: 5), GridItem(spacing: 5), GridItem(spacing: 5)], spacing: 5) {
                ForEach(emoji, id: \.self) { reaction in
                    let alreadySent = message.hasReaction(reaction, from: matrix.userID)

                    Button { react(with: reaction) } label: {
                        Text(reaction)
                            .font(.system(size: 20))
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .background(alreadySent ? Theme.Palette.accent.opacity(0.22) : Theme.Palette.surface,
                                        in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(alreadySent)
                    .opacity(alreadySent ? 0.6 : 1)
                    .accessibilityLabel(alreadySent ? "\(reaction), already sent" : reaction)
                }
            }

            MicroLabel("Reply")
                .padding(.top, 4)

            MessageComposer(room: room, messageToReplyTo: message) {
                dismiss()
            }
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 6)
        .wristlineBackground()
        .presentationBackground(Theme.Palette.background) // improve button visibility.
    }

    /// Reacts to the message and dismisses the sheet.
    func react(with reaction: String) {
        matrix.sendReaction(reaction, to: message, in: room)
        WKInterfaceDevice.current().play(.click)
        dismiss()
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
