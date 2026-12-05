import WidgetKit
import SwiftUI

/// The unread count rendered on the watch face.
struct UnreadEntry: TimelineEntry {
    let date: Date
    let count: Int
}

/// Supplies the last unread total written by the app's App Group.
struct UnreadProvider: TimelineProvider {
    func placeholder(in context: Context) -> UnreadEntry {
        UnreadEntry(date: Date(), count: 3)
    }

    func getSnapshot(in context: Context, completion: @escaping (UnreadEntry) -> Void) {
        completion(UnreadEntry(date: Date(), count: SharedUnreadCount.value))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UnreadEntry>) -> Void) {
        // The app reloads the timeline whenever the total changes.
        let entry = UnreadEntry(date: Date(), count: SharedUnreadCount.value)
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct UnreadComplication: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: SharedUnreadCount.complicationKind, provider: UnreadProvider()) { entry in
            UnreadComplicationView(entry: entry)
                .containerBackground(for: .widget) {
                    Color.clear
                }
        }
        .configurationDisplayName("Unread messages")
        .description("Shows how many messages are waiting.")
        // WidgetKit folds ClockKit's graphicCircular, graphicBezel and
        // graphicExtraLarge into .accessoryCircular, and graphicCorner into
        // .accessoryCorner.
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline, .accessoryCorner])
    }
}

@main
struct WristlineComplications: WidgetBundle {
    var body: some Widget {
        UnreadComplication()
    }
}
