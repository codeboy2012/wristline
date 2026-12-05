import Foundation
import WidgetKit

/// The unread total shared with the widget extension through an App Group.
enum SharedUnreadCount {
    /// The App Group configured on both the watch app and the complication extension.
    static let appGroup = "group.com.codeboy2012.Wristline"

    /// The widget kind used to reload the complication.
    static let complicationKind = "UnreadComplication"

    private static let key = "unreadTotal"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroup)
    }

    /// The last total written by the app, used by the widget to render its entry.
    static var value: Int {
        defaults?.integer(forKey: key) ?? 0
    }

    /// Writes the total and asks WidgetKit to refresh the complication when it changes.
    static func update(_ total: Int) {
        guard let defaults, defaults.integer(forKey: key) != total else { return }

        defaults.set(total, forKey: key)
        WidgetCenter.shared.reloadTimelines(ofKind: complicationKind)
    }
}
