import XCTest
@testable import ChatTaskCore

final class ShortInputHeuristicTests: XCTestCase {
    func testEmptyIsShort() {
        XCTAssertTrue(ShortInputHeuristic.isShortTaskPhrase("   "))
    }

    func testFewWordsIsShort() {
        XCTAssertTrue(ShortInputHeuristic.isShortTaskPhrase("buy milk tomorrow"))
    }

    func testWordCountBoundary() {
        let fourteen = Array(repeating: "word", count: 14).joined(separator: " ")
        let fifteen = Array(repeating: "word", count: 15).joined(separator: " ")
        XCTAssertTrue(ShortInputHeuristic.isShortTaskPhrase(fourteen))
        XCTAssertFalse(ShortInputHeuristic.isShortTaskPhrase(fifteen))
    }

    func testSingleTokenLengthBoundary() {
        XCTAssertTrue(ShortInputHeuristic.isShortTaskPhrase(String(repeating: "字", count: 19)))
        XCTAssertFalse(ShortInputHeuristic.isShortTaskPhrase(String(repeating: "字", count: 20)))
    }
}

final class ShortInputLLMPresentationTests: XCTestCase {
    private func command(
        title: String,
        action: ActionType = .reminder,
        source: ParserSource = .llm,
        notes: String? = "some notes"
    ) -> ParsedCommand {
        ParsedCommand(
            originalText: title,
            actionType: action,
            title: title,
            notes: notes,
            startDate: nil,
            endDate: nil,
            reminderDate: nil,
            confidence: 0.9,
            parserSource: source,
            languageCode: "zh"
        )
    }

    func testNonLLMCommandIsUnchanged() {
        let input = command(title: "提醒我喝水", source: .local)
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "提醒我喝水", command: input)
        XCTAssertEqual(out.command, input)
        XCTAssertEqual(out.reason, "nonLLM")
        XCTAssertFalse(out.isShortInput)
        XCTAssertFalse(out.didModifyTitle)
    }

    func testEditActionsAreUnchanged() {
        let input = command(title: "提醒我喝水", action: .deleteTask)
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "删掉", command: input)
        XCTAssertEqual(out.command, input)
        XCTAssertEqual(out.reason, "editActionNoChange")
    }

    func testLongInputIsUnchanged() {
        let longInput = Array(repeating: "word", count: 20).joined(separator: " ")
        let input = command(title: "Backend title")
        let out = ShortInputLLMPresentation.applyOptionB(userInput: longInput, command: input)
        XCTAssertEqual(out.command, input)
        XCTAssertEqual(out.reason, "notShortInput")
    }

    func testShortReminderCleansChinesePrefixAndClearsNotes() {
        let input = command(title: "提醒我喝水")
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "提醒我喝水", command: input)
        XCTAssertEqual(out.command.title, "喝水")
        XCTAssertNil(out.command.notes)
        XCTAssertTrue(out.isShortInput)
        XCTAssertTrue(out.didModifyTitle)
        XCTAssertEqual(out.reason, "preserveBackendTitle+cleanReminderTitle")
    }

    func testShortReminderCleansClockTimePrefix() {
        let input = command(title: "明天下午3点开会")
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "明天下午3点开会", command: input)
        XCTAssertEqual(out.command.title, "开会")
    }

    func testShortReminderCleansRelativeTimePrefix() {
        let input = command(title: "十分钟后，倒垃圾")
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "十分钟后倒垃圾", command: input)
        XCTAssertEqual(out.command.title, "倒垃圾")
    }

    func testEmptyBackendTitleFallsBackToRawInput() {
        let input = command(title: "  ", action: .calendarEvent)
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "  team sync  ", command: input)
        XCTAssertEqual(out.command.title, "team sync")
        XCTAssertEqual(out.reason, "backendTitleEmptyFallbackRaw")
        XCTAssertNil(out.command.notes)
    }

    func testCleanBackendTitleIsKeptForEvents() {
        let input = command(title: "Dentist", action: .calendarEvent)
        let out = ShortInputLLMPresentation.applyOptionB(userInput: "dentist at 3pm", command: input)
        XCTAssertEqual(out.command.title, "Dentist")
        XCTAssertEqual(out.reason, "preserveBackendTitle")
        XCTAssertFalse(out.didModifyTitle)
    }
}
