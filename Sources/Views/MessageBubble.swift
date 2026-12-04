import SwiftUI

/// A view that displays a string inside a rounded bubble with an optional footnote.
/// Outgoing messages are filled with the signal accent, incoming messages sit on a
/// raised graphite surface and replies are drawn as a quiet quote with an accent bar.
struct MessageBubble: View {
    let text: String
    var footnote: String?
    var isOutgoing: Bool = false
    var isReply: Bool = false
    var alignment: HorizontalAlignment = .leading

    private var textColor: Color {
        if isReply { return Theme.Palette.secondaryText }
        return isOutgoing ? Theme.Palette.onAccent : .primary
    }

    private var footnoteColor: Color {
        isOutgoing && !isReply ? Theme.Palette.onAccent.opacity(0.5) : Theme.Palette.tertiaryText
    }

    var body: some View {
        VStack(alignment: alignment, spacing: 3) {
            Text(text)
                .font(isReply ? Theme.Fonts.micro : Theme.Fonts.body)
                .lineLimit(isReply ? 3 : nil)
                .foregroundStyle(textColor)
                .multilineTextAlignment(alignment == .trailing ? .trailing : .leading)

            if let footnote {
                Text(footnote.uppercased())
                    .font(Theme.Fonts.label)
                    .tracking(0.9)
                    .foregroundStyle(footnoteColor)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(background)
    }

    @ViewBuilder private var background: some View {
        if isReply {
            // A quote rather than a bubble: a surface strip with an accent rule.
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Theme.Palette.surface.opacity(0.7))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Theme.Palette.accent.opacity(0.85))
                        .frame(width: 2)
                }
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        } else {
            let shape = UnevenRoundedRectangle(topLeadingRadius: Theme.Metrics.bubbleRadius,
                                               bottomLeadingRadius: isOutgoing ? Theme.Metrics.bubbleRadius : 5,
                                               bottomTrailingRadius: isOutgoing ? 5 : Theme.Metrics.bubbleRadius,
                                               topTrailingRadius: Theme.Metrics.bubbleRadius,
                                               style: .continuous)
            shape
                .fill(isOutgoing ? Theme.Palette.accent : Theme.Palette.surface)
                .overlay(shape.strokeBorder(isOutgoing ? .clear : Theme.Palette.stroke, lineWidth: 1))
        }
    }
}

struct MessageBubble_Previews: PreviewProvider {
    static var previews: some View {
        VStack(alignment: .leading, spacing: 6) {
            MessageBubble(text: "Hello, World!")
            MessageBubble(text: "Hello, Universe!", footnote: "Edited", isOutgoing: true, alignment: .trailing)
            MessageBubble(text: "Thank you", isReply: true)
        }
        .padding()
        .wristlineBackground()
    }
}
