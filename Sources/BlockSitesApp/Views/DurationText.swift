import Foundation
import NullModeCore

/// User-facing duration and time strings shared by the window and the menu bar.
enum TimeFormatterBridge {
    static func countdown(_ seconds: TimeInterval) -> String {
        TimeFormatter.formatCountdown(seconds)
    }

    /// "25 min", "1 h", "1 h 30 min".
    static func short(_ minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        switch (h, m) {
        case (0, _): return "\(m) min"
        case (_, 0): return "\(h) h"
        default: return "\(h) h \(m) min"
        }
    }

    /// "1 hour 30 minutes".
    static func long(_ minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        let hp = h == 1 ? "1 hour" : "\(h) hours"
        let mp = m == 1 ? "1 minute" : "\(m) minutes"
        switch (h, m) {
        case (0, _): return mp
        case (_, 0): return hp
        default: return "\(hp) \(mp)"
        }
    }

    /// "18:00" in the 24-hour clock, matching the design.
    static func clock(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    static func sites(_ count: Int) -> String {
        count == 1 ? "1 site" : "\(count) sites"
    }
}
