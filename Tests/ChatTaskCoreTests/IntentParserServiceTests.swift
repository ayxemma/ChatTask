import XCTest
@testable import ChatTaskCore

final class IntentParserServiceTests: XCTestCase {
    private let service = IntentParserService(calendar: TestClock.calendar, referenceDate: TestClock.reference)

    private func parse(_ text: String, languageCode: String? = nil) throws -> ParsedCommand {
        try service.parse(text, languageCode: languageCode).get()
    }

    func testRemindMeWithRelativeTimeIsReminder() throws {
        let cmd = try parse("remind me to call mom in 10 minutes", languageCode: "en")
        XCTAssertEqual(cmd.actionType, .reminder)
        XCTAssertEqual(cmd.title, "call mom")
        XCTAssertEqual(cmd.reminderDate, TestClock.date(2026, 3, 4, 10, 10))
        XCTAssertNil(cmd.startDate)
        XCTAssertEqual(cmd.confidence, 0.88)
        XCTAssertEqual(cmd.parserSource, .local)
        XCTAssertEqual(cmd.languageCode, "en")
    }

    func testRemindPrefixWithTimeInMiddleIsStripped() throws {
        let cmd = try parse("remind me in 5 minutes to check the oven")
        XCTAssertEqual(cmd.actionType, .reminder)
        XCTAssertEqual(cmd.title, "check the oven")
        XCTAssertEqual(cmd.reminderDate, TestClock.date(2026, 3, 4, 10, 5))
    }

    func testRelativeTimeWithoutRemindWordIsStillReminder() throws {
        let cmd = try parse("stretch in two hours")
        XCTAssertEqual(cmd.actionType, .reminder)
        XCTAssertEqual(cmd.title, "stretch")
    }

    func testFixedTimeIsCalendarEvent() throws {
        let cmd = try parse("dentist appointment tomorrow at 2pm")
        XCTAssertEqual(cmd.actionType, .calendarEvent)
        XCTAssertEqual(cmd.title, "dentist appointment")
        XCTAssertEqual(cmd.startDate, TestClock.date(2026, 3, 5, 14, 0))
        XCTAssertNil(cmd.reminderDate)
    }

    func testRemindWordWithFixedTimeIsReminder() throws {
        let cmd = try parse("remind me to pay rent tomorrow at 9am")
        XCTAssertEqual(cmd.actionType, .reminder)
        XCTAssertEqual(cmd.title, "pay rent")
        XCTAssertEqual(cmd.reminderDate, TestClock.date(2026, 3, 5, 9, 0))
    }

    func testEventKeywordWithoutDateIsCalendarEvent() throws {
        let cmd = try parse("team meeting")
        XCTAssertEqual(cmd.actionType, .calendarEvent)
        XCTAssertNil(cmd.startDate)
        XCTAssertEqual(cmd.confidence, 0.35)
    }

    func testPlainTextIsUnknown() throws {
        let cmd = try parse("buy milk")
        XCTAssertEqual(cmd.actionType, .unknown)
        XCTAssertEqual(cmd.title, "buy milk")
        XCTAssertEqual(cmd.confidence, 0.35)
    }

    func testDateOnlyFallsBackToFullTextTitleWithLowConfidence() throws {
        let cmd = try parse("tomorrow at 3pm")
        XCTAssertEqual(cmd.actionType, .calendarEvent)
        XCTAssertEqual(cmd.title, "tomorrow at 3pm")
        XCTAssertEqual(cmd.confidence, 0.2)
    }

    func testChineseRelativeTimeIsReminder() throws {
        let cmd = try parse("十分钟后喝水", languageCode: "zh")
        XCTAssertEqual(cmd.actionType, .reminder)
        XCTAssertEqual(cmd.title, "喝水")
        XCTAssertEqual(cmd.reminderDate, TestClock.date(2026, 3, 4, 10, 10))
    }

    func testWhitespaceIsTrimmedAndCollapsed() throws {
        let cmd = try parse("   remember to   water   plants   ")
        XCTAssertEqual(cmd.originalText, "remember to   water   plants")
        XCTAssertEqual(cmd.title, "water plants")
        XCTAssertEqual(cmd.actionType, .reminder)
    }

    func testEmptyInputFails() {
        XCTAssertThrowsError(try parse("   \n "))
    }
}
