import SwiftUI
import WatchKit

/// A view that displays a text field to send messages from.
///
/// watchOS 26 lays a `TextField` out at roughly 52pt tall on its own, so the row is
/// pinned to a single line height and clipped to stop the field overflowing it.
///
/// On watchOS 26 the field is a capsule with a Liquid Glass rim, which is what the
/// system Messages app uses for its composer; earlier versions keep the field's own
/// rounded-rectangle chrome.
struct MessageComposer: View {
    @Environment(MatrixController.self) private var matrix

    let room: Room
    var messageToReplyTo: Message?
    var completion: (() -> Void)?

    @State private var message = ""

    private static let barHeight: CGFloat = 34

    var placeholder: LocalizedStringKey {
        messageToReplyTo == nil ? "Message" : "Reply"
    }

    private var canSend: Bool {
        !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        if #available(watchOS 26.0, *) {
            // the capsule is exactly one line tall, so the row needs no clipping
            HStack(spacing: 6) {
                field
                    .frame(height: Self.barHeight)
                    .clipShape(.capsule)
                    .glassEffect(.regular, in: .capsule)

                sendButton
            }
        } else {
            HStack(spacing: 6) {
                field
                sendButton
            }
            .frame(height: Self.barHeight)
            .clipped()
        }
    }

    private var field: some View {
        TextField(placeholder, text: $message)
            .font(Theme.Fonts.body)
            .submitLabel(.send)
            .onSubmit(send)
    }

    private var sendButton: some View {
        Button(action: send) {
            Image(systemName: "arrow.up")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(canSend ? Theme.Palette.onAccent : Theme.Palette.tertiaryText)
                .frame(width: 28, height: 28)
                .background(Circle().fill(canSend ? Theme.Palette.accent : Theme.Palette.surfaceRaised))
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
        .accessibilityLabel("Send")
    }

    func send() {
        guard !message.isEmpty else { return }

        matrix.sendMessage(message, in: room, asReplyTo: messageToReplyTo)
        completion?()

        WKInterfaceDevice.current().play(.click)
        message = ""
    }
}

struct MessageComposer_Previews: PreviewProvider {
    static let matrix = MatrixController.preview

    static var previews: some View {
        MessageComposer(room: matrix.dataController.room(id: "!test0:example.org")!)
            .environment(matrix)
            .padding()
            .wristlineBackground()
    }
}
