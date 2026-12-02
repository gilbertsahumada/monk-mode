import Foundation

/// Pure helpers behind the custom-duration panel, kept in Core so they can
/// be unit-tested without the UI.
public enum DurationMath {
    /// Largest custom duration the panel allows: 23 h 59 min.
    public static let maxHours = 23

    /// Minutes from `now` until the next time the clock reads `hour`:00.
    /// If that time has already passed today (or is right now), the target
    /// is the same hour tomorrow, so the result is always in 1...1440.
    public static func minutesUntil(hour: Int, from now: Date, calendar: Calendar = .current) -> Int {
        var comps = calendar.dateComponents([.year, .month, .day], from: now)
        comps.hour = hour
        comps.minute = 0
        comps.second = 0
        guard var target = calendar.date(from: comps) else { return 0 }
        if target <= now {
            target = calendar.date(byAdding: .day, value: 1, to: target) ?? target
        }
        return Int((target.timeIntervalSince(now) / 60).rounded())
    }

    /// Steps a custom duration by `delta` minutes, keeping the result in
    /// 0...maxHours h 59 min. Minute steps carry into hours like a clock:
    /// 1 h 55 min + 5 → 2 h 0 min, 1 h 0 min − 5 → 0 h 55 min.
    public static func step(hours: Int, minutes: Int, by delta: Int) -> (hours: Int, minutes: Int) {
        let maxTotal = maxHours * 60 + 59
        let total = min(maxTotal, max(0, hours * 60 + minutes + delta))
        return (total / 60, total % 60)
    }
}
