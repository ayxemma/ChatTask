import XCTest
@testable import ChatTaskCore

final class DateParserTests: XCTestCase {
    private let parser = DateParser(calendar: TestClock.calendar, referenceDate: TestClock.reference)

    private func date(in text: String) -> Date? {
        parser.firstMatch(in: text)?.date
    }

    // MARK: Fixed clock times

    func testTomorrowAtPM() {
        XCTAssertEqual(date(in: "call mom tomorrow at 3pm"), TestClock.date(2026, 3, 5, 15, 0))
    }

    func testTomorrowAtWithMinutesAndDottedMeridiem() {
        XCTAssertEqual(date(in: "standup tomorrow at 9:45 a.m."), TestClock.date(2026, 3, 5, 9, 45))
        XCTAssertEqual(date(in: "dinner tomorrow at 7 p.m."), TestClock.date(2026, 3, 5, 19, 0))
    }

    func testTodayAtKeepsTodayEvenIfTimeHasPassed() {
        // Reference is 10:00; "today at 9:30 am" is in the past but stays on today.
        XCTAssertEqual(date(in: "today at 9:30 am"), TestClock.date(2026, 3, 4, 9, 30))
    }

    func testBareAtTimeLaterTodayStaysToday() {
        XCTAssertEqual(date(in: "gym at 11 pm"), TestClock.date(2026, 3, 4, 23, 0))
    }

    func testBareAtTimeAlreadyPassedRollsToTomorrow() {
        XCTAssertEqual(date(in: "gym at 9am"), TestClock.date(2026, 3, 5, 9, 0))
    }

    func testTwelveAMIsMidnightAndTwelvePMIsNoon() {
        XCTAssertEqual(date(in: "tomorrow at 12 am"), TestClock.date(2026, 3, 5, 0, 0))
        XCTAssertEqual(date(in: "tomorrow at 12 pm"), TestClock.date(2026, 3, 5, 12, 0))
    }

    func testNextWeekday() {
        // Reference is a Wednesday.
        XCTAssertEqual(date(in: "next monday at 8 am"), TestClock.date(2026, 3, 9, 8, 0))
    }

    func testNextSameWeekdayAdvancesOneWeek() {
        XCTAssertEqual(date(in: "next wednesday at 8am"), TestClock.date(2026, 3, 11, 8, 0))
    }

    func testInvalidHourDoesNotMatch() {
        XCTAssertNil(parser.firstMatch(in: "meet at 13 pm"))
    }

    func testClockTimeWithoutMeridiemDoesNotMatch() {
        XCTAssertNil(parser.firstMatch(in: "meet tomorrow at 3"))
    }

    // MARK: Relative English

    func testInDigitMinutes() {
        XCTAssertEqual(date(in: "remind me in 5 minutes"), TestClock.date(2026, 3, 4, 10, 5))
    }

    func testInSpelledMinutes() {
        XCTAssertEqual(date(in: "in twenty five minutes"), TestClock.date(2026, 3, 4, 10, 25))
        XCTAssertEqual(date(in: "in twenty-five minutes"), TestClock.date(2026, 3, 4, 10, 25))
    }

    func testInSpelledHours() {
        XCTAssertEqual(date(in: "stretch in two hours"), TestClock.date(2026, 3, 4, 12, 0))
        XCTAssertEqual(date(in: "in 1 hour"), TestClock.date(2026, 3, 4, 11, 0))
    }

    func testZeroOrUnknownAmountDoesNotMatch() {
        XCTAssertNil(parser.firstMatch(in: "in 0 minutes"))
        XCTAssertNil(parser.firstMatch(in: "in many minutes"))
    }

    // MARK: Relative Chinese

    func testChineseMinutes() {
        XCTAssertEqual(date(in: "十分钟后喝水"), TestClock.date(2026, 3, 4, 10, 10))
        XCTAssertEqual(date(in: "二十三分钟后"), TestClock.date(2026, 3, 4, 10, 23))
    }

    func testChineseHours() {
        XCTAssertEqual(date(in: "两小时后开会"), TestClock.date(2026, 3, 4, 12, 0))
        XCTAssertEqual(date(in: "十五小时后"), TestClock.date(2026, 3, 5, 1, 0))
    }

    // MARK: Match range

    func testMatchRangeCoversOnlyTheTimePhrase() throws {
        let text = "call mom tomorrow at 3pm"
        let match = try XCTUnwrap(parser.firstMatch(in: text))
        XCTAssertEqual(String(text[match.range]), "tomorrow at 3pm")
    }

    func testNoDateReturnsNil() {
        XCTAssertNil(parser.firstMatch(in: "buy milk"))
        XCTAssertNil(parser.firstMatch(in: ""))
    }
}
