import XCTest
@testable import ChatTaskCore

final class LocalTaskParserTests: XCTestCase {
    func testUsesGivenTimeZoneAndLanguagePrefix() async throws {
        let parser = LocalTaskParser()
        let cmd = try await parser.parse(
            text: "remind me to stretch in 15 minutes",
            now: TestClock.reference,
            localeIdentifier: "en-US",
            timeZoneIdentifier: "UTC",
            activeTaskContext: nil
        )
        XCTAssertEqual(cmd.actionType, .reminder)
        XCTAssertEqual(cmd.title, "stretch")
        XCTAssertEqual(cmd.languageCode, "en")
        XCTAssertEqual(cmd.reminderDate, TestClock.date(2026, 3, 4, 10, 15))
    }

    func testClockTimeIsInterpretedInRequestedTimeZone() async throws {
        let parser = LocalTaskParser()
        // 10:00 UTC is 05:00 in New York (EST, UTC-5) on 2026-03-04.
        let cmd = try await parser.parse(
            text: "lunch tomorrow at 1pm",
            now: TestClock.reference,
            localeIdentifier: "en-US",
            timeZoneIdentifier: "America/New_York",
            activeTaskContext: nil
        )
        // 1pm EST on 2026-03-05 = 18:00 UTC.
        XCTAssertEqual(cmd.startDate, TestClock.date(2026, 3, 5, 18, 0))
    }

    func testEmptyTextThrows() async {
        do {
            _ = try await LocalTaskParser().parse(
                text: "  ",
                now: TestClock.reference,
                localeIdentifier: "en-US",
                timeZoneIdentifier: "UTC",
                activeTaskContext: nil
            )
            XCTFail("Expected an error for empty input")
        } catch {
            // expected
        }
    }
}

final class LocalTranscriptEvaluatorTests: XCTestCase {
    private struct FailingParser: TaskParsing {
        func parse(
            text: String,
            now: Date,
            localeIdentifier: String,
            timeZoneIdentifier: String,
            activeTaskContext: ChatActiveTaskContext?
        ) async throws -> ParsedCommand {
            throw TaskParsingError.llmNotImplemented
        }
    }

    func testEmptyTranscriptReturnsNil() async {
        let evaluator = LocalTranscriptEvaluator()
        let result = await evaluator.evaluate(transcript: " \n ", now: TestClock.reference)
        XCTAssertNil(result)
    }

    func testValidTranscriptReturnsCommand() async {
        let evaluator = LocalTranscriptEvaluator()
        let result = await evaluator.evaluate(
            transcript: "  remind me to call mom in 10 minutes  ",
            now: TestClock.reference,
            localeIdentifier: "en-US",
            timeZoneIdentifier: "UTC"
        )
        XCTAssertEqual(result?.title, "call mom")
        XCTAssertEqual(result?.originalText, "remind me to call mom in 10 minutes")
    }

    func testParserErrorReturnsNil() async {
        let evaluator = LocalTranscriptEvaluator(localParser: FailingParser())
        let result = await evaluator.evaluate(transcript: "anything", now: TestClock.reference)
        XCTAssertNil(result)
    }
}
