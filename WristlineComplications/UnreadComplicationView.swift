import SwiftUI
import WidgetKit

/// The complication's content for every supported accessory family.
struct UnreadComplicationView: View {
    @Environment(\.widgetFamily) private var family
    let entry: UnreadEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            // Also covers the graphic bezel and extra-large circular slots.
            ZStack {
                AccessoryWidgetBackground()
                Text(compactCount)
                    .font(.system(size: 19, weight: .semibold, design: .rounded))
                    .widgetAccentable()
            }
            .widgetLabel {
                Text(inlineText)
            }

        case .accessoryRectangular:
            HStack(spacing: 5) {
                Image(systemName: "envelope.fill")
                    .font(.system(size: 16, weight: .semibold))

                VStack(alignment: .leading, spacing: 0) {
                    Text(compactCount)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    Text(summary)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

        case .accessoryInline:
            Label(inlineText, systemImage: "envelope.fill")

        case .accessoryCorner:
            // The corner slot is the WidgetKit home of the old graphic corner
            // and graphic bezel complications; the curved label is the bezel.
            Image(systemName: "envelope.fill")
                .font(.system(size: 15, weight: .semibold))
                .widgetAccentable()
                .widgetLabel {
                    Text(inlineText)
                }

        default:
            Text(compactCount)
                .font(.system(size: 19, weight: .semibold, design: .rounded))
        }
    }

    /// The count as it fits on a watch face, capped like the old ClockKit complication.
    private var compactCount: String {
        entry.count > 99 ? "99+" : "\(entry.count)"
    }

    /// The full count with its noun, for the rectangular family.
    private var summary: String {
        entry.count == 1 ? "unread message" : "unread messages"
    }

    /// The count as a single line for the inline family.
    private var inlineText: String {
        entry.count == 1 ? "1 unread" : "\(entry.count) unread"
    }
}
