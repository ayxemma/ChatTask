import XCTest
@testable import ChatTaskCore

final class ReminderAlertStyleTests: XCTestCase {
    func testResolvedDefaultsToNormal() {
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: nil), .normal)
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: "   "), .normal)
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: "garbage"), .normal)
    }

    func testResolvedMigratesLegacyValues() {
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: "silent"), .normal)
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: "default"), .normal)
    }

    func testResolvedKeepsKnownValues() {
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: "important"), .important)
        XCTAssertEqual(ReminderAlertStyle.resolved(fromRaw: "normal"), .normal)
    }

    func testParsedUnderstandsAliases() {
        XCTAssertEqual(ReminderAlertStyle.parsed(fromRaw: "Sound and Vibration"), .important)
        XCTAssertEqual(ReminderAlertStyle.parsed(fromRaw: "alarm-like"), .important)
        XCTAssertEqual(ReminderAlertStyle.parsed(fromRaw: "vibrate_only"), .normal)
        XCTAssertEqual(ReminderAlertStyle.parsed(fromRaw: "重要"), .important)
        XCTAssertEqual(ReminderAlertStyle.parsed(fromRaw: "静音"), .normal)
    }

    func testParsedReturnsNilForUnknownOrEmpty() {
        XCTAssertNil(ReminderAlertStyle.parsed(fromRaw: "purple"))
        XCTAssertNil(ReminderAlertStyle.parsed(fromRaw: nil))
        XCTAssertNil(ReminderAlertStyle.parsed(fromRaw: "  "))
    }
}

final class TaskScheduleHelpersTests: XCTestCase {
    private let cal = TestClock.calendar

    func testNoDateReturnsNil() {
        XCTAssertNil(TaskScheduleHelpers.scheduledDate(
            calendar: cal,
            hasDate: false,
            daySelection: TestClock.reference,
            hasSpecificTime: true,
            timeSelection: TestClock.reference
        ))
    }

    func testAnytimeUsesStartOfDay() {
        let result = TaskScheduleHelpers.scheduledDate(
            calendar: cal,
            hasDate: true,
            daySelection: TestClock.date(2026, 3, 7, 16, 40),
            hasSpecificTime: false,
            timeSelection: TestClock.reference
        )
        XCTAssertEqual(result, TestClock.date(2026, 3, 7, 0, 0))
    }

    func testSpecificTimeCombinesDayAndClockAndDropsSeconds() {
        let timeWithSeconds = TestClock.date(2026, 1, 1, 18, 25).addingTimeInterval(42)
        let result = TaskScheduleHelpers.scheduledDate(
            calendar: cal,
            hasDate: true,
            daySelection: TestClock.date(2026, 3, 7, 3, 0),
            hasSpecificTime: true,
            timeSelection: timeWithSeconds
        )
        XCTAssertEqual(result, TestClock.date(2026, 3, 7, 18, 25))
    }
}
