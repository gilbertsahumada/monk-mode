import XCTest
@testable import NullModeCore

final class DurationMathTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    private func date(_ h: Int, _ m: Int, _ s: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: h, minute: m, second: s))!
    }

    func testMinutesUntilLaterToday() {
        XCTAssertEqual(DurationMath.minutesUntil(hour: 18, from: date(16, 30), calendar: calendar), 90)
    }

    func testMinutesUntilRollsToTomorrowWhenPassed() {
        XCTAssertEqual(DurationMath.minutesUntil(hour: 18, from: date(20, 0), calendar: calendar), 22 * 60)
    }

    func testMinutesUntilExactHourIsTomorrow() {
        XCTAssertEqual(DurationMath.minutesUntil(hour: 22, from: date(22, 0), calendar: calendar), 24 * 60)
    }

    func testMinutesUntilRoundsSeconds() {
        XCTAssertEqual(DurationMath.minutesUntil(hour: 18, from: date(17, 58, 50), calendar: calendar), 1)
    }

    func testStepCarriesIntoHours() {
        XCTAssertTrue(DurationMath.step(hours: 1, minutes: 55, by: 5) == (2, 0))
        XCTAssertTrue(DurationMath.step(hours: 1, minutes: 0, by: -5) == (0, 55))
    }

    func testStepClampsAtBounds() {
        XCTAssertTrue(DurationMath.step(hours: 0, minutes: 0, by: -5) == (0, 0))
        XCTAssertTrue(DurationMath.step(hours: 23, minutes: 59, by: 60) == (23, 59))
        XCTAssertTrue(DurationMath.step(hours: 23, minutes: 30, by: 60) == (23, 59))
    }

    func testRulerStopsSnapRules() {
        let stops = DurationMath.rulerStops
        XCTAssertEqual(stops.first, 1)
        XCTAssertEqual(stops.last, 240)
        XCTAssertEqual(Array(stops.prefix(5)), [1, 2, 3, 4, 5])
        XCTAssertTrue(stops.contains(55) && stops.contains(60) && stops.contains(75))
        XCTAssertFalse(stops.contains(70))
        XCTAssertEqual(stops, stops.sorted())
    }

    func testNearestRulerIndex() {
        let stops = DurationMath.rulerStops
        XCTAssertEqual(stops[DurationMath.nearestRulerIndex(to: 60)], 60)
        XCTAssertEqual(stops[DurationMath.nearestRulerIndex(to: 0)], 1)
        XCTAssertEqual(stops[DurationMath.nearestRulerIndex(to: 999)], 240)
        XCTAssertEqual(stops[DurationMath.nearestRulerIndex(to: 65)], 60)
        XCTAssertEqual(stops[DurationMath.nearestRulerIndex(to: 70)], 75)
        XCTAssertEqual(stops[DurationMath.nearestRulerIndex(to: 7)], 5)
    }
}
