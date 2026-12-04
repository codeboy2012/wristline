import SwiftUI

/// A view that displays a local echo for an outgoing message along with
/// any errors that may have occurred.
struct MessageTransactionView: View {
    @Environment(MatrixController.self) private var matrix
    let transaction: MessageTransaction

    @State private var isPresentingError = false

    var body: some View {
        HStack(spacing: 4) {
            MessageBubble(text: transaction.originalMessage,
                          footnote: transaction.isDelivered ? nil : "Sending",
                          isOutgoing: true,
                          alignment: .trailing)
                .opacity(transaction.isDelivered ? 1 : 0.6)

            if transaction.error != nil {
                Button { isPresentingError = true } label: {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.Palette.danger)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Message failed to send")
            }
        }
        .alert(isPresented: $isPresentingError) {
            Alert(title: Text("Failed to Send"),
                  primaryButton: .default(Text("Retry"), action: retry),
                  secondaryButton: .destructive(Text("Discard"), action: discard))
        }
    }

    /// Attempts to retry sending a failed transaction.
    func retry() {
        matrix.retryTransaction(transaction)
    }

    /// Removes the unsent message from the transaction store.
    func discard() {
        TransactionManager.shared.remove(transaction)
    }
}

struct MessageTransactionView_Previews: PreviewProvider {

    static var previews: some View {
        let transaction = MessageTransaction(id: "1", message: "Hello, World!", roomID: "!1:example.com")
        MessageTransactionView(transaction: transaction)
            .padding()
            .wristlineBackground()
    }
}
