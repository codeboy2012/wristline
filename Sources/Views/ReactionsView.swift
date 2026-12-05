import SwiftUI

/// A view that displays a horizontally scrolling list of grouped reactions
struct ReactionsView: View {
    let reactions: [AggregatedReaction]
    let alignment: HorizontalAlignment

    var body: some View {
        AlignedScrollView(alignment: alignment, showsIndicators: false) {
            HStack(spacing: 3) {
                ForEach(reactions, id: \.key) { reaction in
                    let isMine = reaction.eventIDToRedact != nil

                    HStack(spacing: 3) {
                        Text(reaction.key)
                        Text(String(reaction.count))
                            .font(Theme.Fonts.label)
                            .monospacedDigit()
                    }
                    .foregroundStyle(isMine ? Theme.Palette.onAccent : .primary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(isMine ? Theme.Palette.accent : Theme.Palette.surfaceRaised, in: Capsule())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("\(reaction.key), \(reaction.count)"))
                }
            }
        }
    }
}

struct ReactionsView_Previews: PreviewProvider {
    static var previews: some View {
        ReactionsView(reactions: [
            AggregatedReaction(key: "👍", count: 3, eventIDToRedact: nil),
            AggregatedReaction(key: "😄", count: 2, eventIDToRedact: "smile"),
            AggregatedReaction(key: "🟩", count: 10, eventIDToRedact: nil),
            AggregatedReaction(key: "🟨", count: 1, eventIDToRedact: "yellow")
        ], alignment: .leading)
        .padding()
        .wristlineBackground()
    }
}
