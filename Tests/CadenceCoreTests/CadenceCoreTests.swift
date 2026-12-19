import CadenceCore
import Foundation
import XCTest

final class CadenceCoreTests: XCTestCase {
    func testCharBreakdownAndWPM() {
        let words = ["rhythm", "is", "quiet"]
        let typed = ["rhythm", "iz", "quie"]
        let stats = TypingMetrics.computeCharBreakdown(
            mode: .words,
            words: words,
            typedWords: typed,
            currentWordIndex: 2,
            currentInput: "quie",
            isFinished: true
        )
        // word 0: 6 correct + 1 space = 7
        // word 1: 'i' correct, 'z' wrong, space wrong -> +1 correct, +2 incorrect (subtotal 8)
        // word 2: 4 correct ('q','u','i','e') -> 7 + 1 + 4 = 12
        XCTAssertEqual(stats.correct, 12)
        XCTAssertEqual(stats.incorrect, 2)
        XCTAssertEqual(stats.extra, 0)

        let wpm = TypingMetrics.computeWPM(correctChars: 250, elapsedSeconds: 30.0)
        XCTAssertEqual(wpm, 100.0, accuracy: 0.001)

        let acc = TypingMetrics.computeAccuracy(correctKeystrokes: 95, totalKeystrokes: 100)
        XCTAssertEqual(acc, 95.0, accuracy: 0.001)
    }

    func testExtraAndMissedChars() {
        let words = ["calm", "paper"]
        let typed = ["calmmm", "pa"]
        let stats = TypingMetrics.computeCharBreakdown(
            mode: .time,
            words: words,
            typedWords: typed,
            currentWordIndex: 2,
            currentInput: "",
            isFinished: false
        )
        XCTAssertEqual(stats.correct, 6) // calm (4) + pa (2)
        XCTAssertEqual(stats.extra, 2)   // mm
        XCTAssertEqual(stats.missed, 3)  // per
        XCTAssertEqual(stats.incorrect, 2) // two spaces after mismatched words
    }

    func testConsistencyStability() {
        let steady = [
            TestSamplePoint(second: 1, wpm: 100, rawWpm: 100, errors: 0),
            TestSamplePoint(second: 2, wpm: 100, rawWpm: 100, errors: 0),
            TestSamplePoint(second: 3, wpm: 100, rawWpm: 100, errors: 0)
        ]
        XCTAssertEqual(TypingMetrics.computeConsistency(from: steady), 100.0, accuracy: 0.001)

        let erratic = [
            TestSamplePoint(second: 1, wpm: 50, rawWpm: 50, errors: 0),
            TestSamplePoint(second: 2, wpm: 150, rawWpm: 150, errors: 0)
        ]
        XCTAssertEqual(TypingMetrics.computeConsistency(from: erratic), 50.0, accuracy: 0.001)
    }

    func testTranslucencyOpacityCurvesMatchDesignSystem() {
        // Canonical Atelier Astra Design System formulas
        XCTAssertEqual(TypingMetrics.canvasTintOpacity(isDark: true, translucencyLevel: 1.0, isTranslucent: true), 0.16, accuracy: 0.0001)
        XCTAssertEqual(TypingMetrics.sidebarTintOpacity(isDark: true, translucencyLevel: 1.0, isTranslucent: true), 0.10, accuracy: 0.0001)
        XCTAssertEqual(TypingMetrics.canvasTintOpacity(isDark: false, translucencyLevel: 1.0, isTranslucent: true), 0.24, accuracy: 0.0001)
        XCTAssertEqual(TypingMetrics.sidebarTintOpacity(isDark: false, translucencyLevel: 1.0, isTranslucent: true), 0.18, accuracy: 0.0001)

        XCTAssertEqual(TypingMetrics.canvasTintOpacity(isDark: true, translucencyLevel: 0.0, isTranslucent: true), 0.96, accuracy: 0.0001)
        XCTAssertEqual(TypingMetrics.canvasTintOpacity(isDark: false, translucencyLevel: 1.0, isTranslucent: false), 1.0, accuracy: 0.0001)
    }

    func testFreshInstallDefaultsAndUpgradeSafeDecoding() throws {
        // Fresh install defaults
        let fresh = CadencePreferences()
        XCTAssertEqual(fresh.surfaceMode, .system)
        XCTAssertTrue(fresh.isTranslucentGlass)
        XCTAssertEqual(fresh.translucencyLevel, 1.0, accuracy: 0.0001)
        XCTAssertFalse(fresh.hasCompletedOnboarding)

        // Legacy v1.0 preferences.json without surfaceMode, translucencyLevel, or hasCompletedOnboarding
        let legacyJSON = """
        {
          "themeID": "atelierAstra",
          "mode": "words",
          "wordLimit": 50,
          "allowCapitals": false,
          "switchProfile": "creamy",
          "isTranslucentGlass": false,
          "backdropOpacity": 0.48
        }
        """
        let decoded = try JSONDecoder().decode(CadencePreferences.self, from: Data(legacyJSON.utf8))
        XCTAssertEqual(decoded.surfaceMode, .system)
        XCTAssertTrue(decoded.isTranslucentGlass)
        XCTAssertEqual(decoded.translucencyLevel, 1.0, accuracy: 0.0001)
        // Upgrade-safe: existing users never get nagged by fresh-install onboarding
        XCTAssertTrue(decoded.hasCompletedOnboarding)
        // User typing preferences preserved verbatim
        XCTAssertEqual(decoded.mode, .words)
        XCTAssertEqual(decoded.wordLimit, 50)
        XCTAssertFalse(decoded.allowCapitals)
        XCTAssertEqual(decoded.switchProfile, .creamy)
    }

    func testLegacyHistoryRecordDecoding() throws {
        let legacyRecordJSON = """
        {
          "id": "11111111-2222-3333-4444-555555555555",
          "timestamp": "2026-11-27T12:00:00Z",
          "mode": "time",
          "subValue": 30,
          "wordSet": "english200",
          "includePunctuation": false,
          "includeNumbers": false,
          "wpm": 108.5,
          "rawWpm": 112.0,
          "accuracy": 97.5,
          "consistency": 88.0,
          "correctChars": 270,
          "incorrectChars": 5,
          "extraChars": 1,
          "missedChars": 0,
          "elapsedSeconds": 30.0,
          "themeID": "serikaDark",
          "samples": [],
          "isPersonalBest": true
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let record = try decoder.decode(TestResultRecord.self, from: Data(legacyRecordJSON.utf8))
        XCTAssertEqual(record.wpm, 108.5, accuracy: 0.001)
        XCTAssertEqual(record.surfaceMode, .blackboard)
        XCTAssertEqual(record.modeBadge, "time 30s")
        XCTAssertTrue(record.isPersonalBest)
    }

    func testWordBankLowercaseAndQuoteSelection() {
        let words = WordBank.generateWords(
            count: 40,
            wordSet: .code,
            includePunctuation: true,
            includeNumbers: true,
            allowCapitals: false
        )
        XCTAssertEqual(words.count, 40)
        for word in words {
            XCTAssertEqual(word, word.lowercased())
        }

        let first = WordBank.quotes[0]
        let next = WordBank.randomQuote(excluding: first.text)
        XCTAssertNotEqual(next.text, first.text)
    }

    func testCaptureIsolatedPersistenceDoesNotWrite() {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("cadence-test-\(UUID().uuidString)")
        let persistence = CadencePersistence(directory: tmp, isCaptureIsolated: true)
        persistence.savePreferences(CadencePreferences())
        persistence.saveHistory([])
        XCTAssertFalse(FileManager.default.fileExists(atPath: tmp.path))
    }
}
