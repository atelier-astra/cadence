import Foundation

enum CadenceTab: String, CaseIterable, Identifiable, Sendable {
    case type
    case history
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .type: "Type"
        case .history: "History"
        case .settings: "Settings"
        }
    }

    var icon: String {
        switch self {
        case .type: "keyboard"
        case .history: "chart.xyaxis.line"
        case .settings: "slider.horizontal.3"
        }
    }
}

enum TestMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case time
    case words
    case quote
    case zen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .time: "Time"
        case .words: "Words"
        case .quote: "Quote"
        case .zen: "Zen"
        }
    }

    var icon: String {
        switch self {
        case .time: "clock"
        case .words: "textformat.abc"
        case .quote: "quote.opening"
        case .zen: "wind"
        }
    }
}

enum WordSet: String, CaseIterable, Identifiable, Codable, Sendable {
    case english200
    case englishExtended
    case code

    var id: String { rawValue }

    var title: String {
        switch self {
        case .english200: "English"
        case .englishExtended: "Extended"
        case .code: "Code"
        }
    }
}

enum SwitchSoundProfile: String, CaseIterable, Identifiable, Codable, Sendable {
    case thock
    case creamy
    case clicky
    case typewriter
    case silent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .thock: "Thock"
        case .creamy: "Creamy"
        case .clicky: "Clicky"
        case .typewriter: "Typewriter"
        case .silent: "Silent"
        }
    }

    var subtitle: String {
        switch self {
        case .thock: "Deep lubed PBT linear"
        case .creamy: "Warm marble POM knock"
        case .clicky: "Crisp tactile click-bar"
        case .typewriter: "Mechanical hammer strike"
        case .silent: "Audio muted"
        }
    }
}

enum CaretStyle: String, CaseIterable, Identifiable, Codable, Sendable {
    case line
    case block
    case underline

    var id: String { rawValue }

    var title: String {
        switch self {
        case .line: "Line"
        case .block: "Block"
        case .underline: "Underline"
        }
    }
}

enum PaceCaretMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case off
    case personalBest
    case average
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off: "Off"
        case .personalBest: "PB"
        case .average: "Avg"
        case .custom: "Custom"
        }
    }
}

enum FontScalePreset: String, CaseIterable, Identifiable, Codable, Sendable {
    case compact
    case classic
    case large

    var id: String { rawValue }

    var title: String {
        switch self {
        case .compact: "Compact"
        case .classic: "Classic"
        case .large: "Large"
        }
    }

    var pointSize: CGFloat {
        switch self {
        case .compact: 22
        case .classic: 26
        case .large: 31
        }
    }

    var lineHeight: CGFloat {
        switch self {
        case .compact: 38
        case .classic: 46
        case .large: 54
        }
    }
}

struct TestSamplePoint: Codable, Sendable, Identifiable {
    var id: Int { second }
    let second: Int
    let wpm: Double
    let rawWpm: Double
    let errors: Int
}

struct TestResultRecord: Identifiable, Codable, Sendable {
    let id: UUID
    let timestamp: Date
    let mode: TestMode
    let subValue: Int // seconds for .time, word count for .words, quote length for .quote
    let wordSet: WordSet
    let includePunctuation: Bool
    let includeNumbers: Bool
    let wpm: Double
    let rawWpm: Double
    let accuracy: Double
    let consistency: Double
    let correctChars: Int
    let incorrectChars: Int
    let extraChars: Int
    let missedChars: Int
    let elapsedSeconds: Double
    let themeID: CadenceThemeID
    let quoteAuthor: String?
    let samples: [TestSamplePoint]
    let isPersonalBest: Bool

    var modeBadge: String {
        switch mode {
        case .time: "time \(subValue)s"
        case .words: "words \(subValue)"
        case .quote: "quote"
        case .zen: "zen"
        }
    }

    var pbKey: String {
        "\(mode.rawValue)-\(subValue)-\(wordSet.rawValue)"
    }
}

struct CadencePreferences: Codable, Sendable {
    var themeID: CadenceThemeID = .atelierAstra
    var mode: TestMode = .time
    var timeLimit: Int = 30
    var wordLimit: Int = 25
    var wordSet: WordSet = .english200
    var includePunctuation: Bool = false
    var includeNumbers: Bool = false
    var allowCapitals: Bool = true
    var switchProfile: SwitchSoundProfile = .thock
    var soundVolume: Double = 0.74
    var isSoundEnabled: Bool = true
    var smoothCaret: Bool = true
    var caretStyle: CaretStyle = .line
    var paceCaretMode: PaceCaretMode = .personalBest
    var paceTargetWPM: Int = 80
    var fontScale: FontScalePreset = .classic
    var isTranslucentGlass: Bool = false
    var backdropOpacity: Double = 0.48
    var desktopBlurEnabled: Bool = true
    var showLiveWPM: Bool = true
    var blindMode: Bool = false
    var stopOnError: Bool = false

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        themeID = try c.decodeIfPresent(CadenceThemeID.self, forKey: .themeID) ?? .atelierAstra
        mode = try c.decodeIfPresent(TestMode.self, forKey: .mode) ?? .time
        timeLimit = try c.decodeIfPresent(Int.self, forKey: .timeLimit) ?? 30
        wordLimit = try c.decodeIfPresent(Int.self, forKey: .wordLimit) ?? 25
        wordSet = try c.decodeIfPresent(WordSet.self, forKey: .wordSet) ?? .english200
        includePunctuation = try c.decodeIfPresent(Bool.self, forKey: .includePunctuation) ?? false
        includeNumbers = try c.decodeIfPresent(Bool.self, forKey: .includeNumbers) ?? false
        allowCapitals = try c.decodeIfPresent(Bool.self, forKey: .allowCapitals) ?? true
        switchProfile = try c.decodeIfPresent(SwitchSoundProfile.self, forKey: .switchProfile) ?? .thock
        soundVolume = try c.decodeIfPresent(Double.self, forKey: .soundVolume) ?? 0.74
        isSoundEnabled = try c.decodeIfPresent(Bool.self, forKey: .isSoundEnabled) ?? true
        smoothCaret = try c.decodeIfPresent(Bool.self, forKey: .smoothCaret) ?? true
        caretStyle = try c.decodeIfPresent(CaretStyle.self, forKey: .caretStyle) ?? .line
        paceCaretMode = try c.decodeIfPresent(PaceCaretMode.self, forKey: .paceCaretMode) ?? .personalBest
        paceTargetWPM = try c.decodeIfPresent(Int.self, forKey: .paceTargetWPM) ?? 80
        fontScale = try c.decodeIfPresent(FontScalePreset.self, forKey: .fontScale) ?? .classic
        isTranslucentGlass = try c.decodeIfPresent(Bool.self, forKey: .isTranslucentGlass) ?? false
        backdropOpacity = try c.decodeIfPresent(Double.self, forKey: .backdropOpacity) ?? 0.48
        desktopBlurEnabled = try c.decodeIfPresent(Bool.self, forKey: .desktopBlurEnabled) ?? true
        showLiveWPM = try c.decodeIfPresent(Bool.self, forKey: .showLiveWPM) ?? true
        blindMode = try c.decodeIfPresent(Bool.self, forKey: .blindMode) ?? false
        stopOnError = try c.decodeIfPresent(Bool.self, forKey: .stopOnError) ?? false
    }
}

final class CadencePersistence: Sendable {
    private let historyURL: URL
    private let prefsURL: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let folder = appSupport.appendingPathComponent("Cadence", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.historyURL = folder.appendingPathComponent("history.json")
        self.prefsURL = folder.appendingPathComponent("preferences.json")
    }

    func loadHistory() -> [TestResultRecord] {
        guard let data = try? Data(contentsOf: historyURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([TestResultRecord].self, from: data)) ?? []
    }

    func saveHistory(_ records: [TestResultRecord]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(records) else { return }
        try? data.write(to: historyURL, options: .atomic)
    }

    func loadPreferences() -> CadencePreferences {
        guard let data = try? Data(contentsOf: prefsURL) else { return CadencePreferences() }
        let decoder = JSONDecoder()
        return (try? decoder.decode(CadencePreferences.self, from: data)) ?? CadencePreferences()
    }

    func savePreferences(_ prefs: CadencePreferences) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(prefs) else { return }
        try? data.write(to: prefsURL, options: .atomic)
    }

    var folderURL: URL {
        historyURL.deletingLastPathComponent()
    }
}
