import Foundation

extension Date {
    /// A date formatter with a `timeStyle` of `.short` and a `dateStyle` of `.none`.
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter
    }()
    
    /// A relative date formatter with the default behaviour.
    static let relativeDateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        return formatter
    }()
    
    /// A date formatter for the day markers in a conversation, such as "Mon 3 Nov".
    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEEdMMM")
        return formatter
    }()
    
    /// A string containing the date's time if the date was today, otherwise containing a relative time or date interval.
    var relativeString: String {
        if Calendar.current.isDateInToday(self) {
            return Self.timeFormatter.string(from: self)
        } else {
            return Self.relativeDateFormatter.localizedString(for: self, relativeTo: Date())
        }
    }
    
    /// A label for the separator shown above the first message of a day.
    var daySeparatorString: String {
        if Calendar.current.isDateInToday(self) {
            return NSLocalizedString("Today", comment: "A message was sent today")
        } else if Calendar.current.isDateInYesterday(self) {
            return NSLocalizedString("Yesterday", comment: "A message was sent yesterday")
        } else {
            return Self.dayFormatter.string(from: self)
        }
    }
}
