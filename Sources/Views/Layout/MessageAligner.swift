import SwiftUI

/// A view that will lay out its content appropriately depending on whether it
/// represents a message from the current user or someone else.
struct MessageAligner<Content: View>: View {
    let isCurrentUser: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack {
            if isCurrentUser {
                Spacer(minLength: 12)
            }

            content()

            if !isCurrentUser {
                Spacer(minLength: 12)
            }
        }
        .padding(isCurrentUser ? .leading : .trailing, 16)
    }
}
