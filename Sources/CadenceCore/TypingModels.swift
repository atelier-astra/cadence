import Foundation

/// User-selectable Atelier Astra physical surface mode.
/// Fresh installs default to `.system` (Match macOS).
public enum StudioSurfaceMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case system
    case blackboard
    case paper

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .system: "Match macOS"
        case .blackboard: "Blackboard"
        case .paper: "Paper"
        }
    }

    public var subtitle: String {
        switch self {
        case .system: "Follows macOS theme"
        case .blackboard: "Matte slate & chalk"
        case .paper: "Cotton paper & ink"
        }
    }

    public var icon: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .blackboard: "moon.fill"
        case .paper: "sun.max.fill"
        }
    }
}

public enum CadenceTab: String, CaseIterable, Identifiable, Sendable {
    case type
    case history

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .type: "Type"
        case .history: "History"
        }
    }

    public var icon: String {
        switch self {
        case .type: "keyboard"
        case .history: "chart.xyaxis.line"
        }
    }

    public var shortcutDigit: String {
        switch self {
        case .type: "1"
        case .history: "2"
        }
    }
}

public enum TestMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case time
    case words
    case quote
    case zen

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .time: "Time"
        case .words: "Words"
        case .quote: "Quote"
        case .zen: "Zen"
        }
    }

    public var icon: String {
        switch self {
        case .time: "clock"
        case .words: "textformat.abc"
        case .quote: "quote.opening"
        case .zen: "wind"
        }
    }
}

public enum WordSet: String, CaseIterable, Identifiable, Codable, Sendable {
    case english200
    case englishExtended
    case code

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .english200: "English"
        case .englishExtended: "Extended"
        case .code: "Code"
        }
    }
}

public enum SwitchSoundProfile: String, CaseIterable, Identifiable, Codable, Sendable {
    case thock
    case creamy
    case clicky
    case typewriter
    case silent

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .thock: "Thock"
        case .creamy: "Creamy"
        case .clicky: "Clicky"
        case .typewriter: "Typewriter"
        case .silent: "Silent"
        }
    }

    public var subtitle: String {
        switch self {
        case .thock: "Deep lubed PBT linear"
        case .creamy: "Warm marble POM knock"
        case .clicky: "Crisp tactile click-bar"
        case .typewriter: "Mechanical hammer strike"
        case .silent: "Audio muted"
        }
    }
}

public enum CaretStyle: String, CaseIterable, Identifiable, Codable, Sendable {
    case line
    case block
    case underline

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .line: "Line"
        case .block: "Block"
        case .underline: "Underline"
        }
    }
}

public enum PaceCaretMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case off
    case personalBest
    case average
    case custom

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .off: "Off"
        case .personalBest: "PB"
        case .average: "Avg"
        case .custom: "Custom"
        }
    }
}

public enum FontScalePreset: String, CaseIterable, Identifiable, Codable, Sendable {
    case compact
    case classic
    case large

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .compact: "Compact"
        case .classic: "Classic"
        case .large: "Large"
        }
    }

    public var pointSize: CGFloat {
        switch self {
        case .compact: 22
        case .classic: 26
        case .large: 31
        }
    }

    public var lineHeight: CGFloat {
        switch self {
        case .compact: 38
        case .classic: 46
        case .large: 54
        }
    }
}

public struct TestSamplePoint: Codable, Sendable, Identifiable, Equatable {
    public var id: Int { second }
    public let second: Int
    public let wpm: Double
    public let rawWpm: Double
    public let errors: Int

    public init(second: Int, wpm: Double, rawWpm: Double, errors: Int) {
        self.second = second
        self.wpm = wpm
        self.rawWpm = rawWpm
        self.errors = errors
    }
}

public struct TestResultRecord: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let timestamp: Date
    public let mode: TestMode
    public let subValue: Int
    public let wordSet: WordSet
    public let includePunctuation: Bool
    public let includeNumbers: Bool
    public let wpm: Double
    public let rawWpm: Double
    public let accuracy: Double
    public let consistency: Double
    public let correctChars: Int
    public let incorrectChars: Int
    public let extraChars: Int
    public let missedChars: Int
    public let elapsedSeconds: Double
    public let surfaceMode: StudioSurfaceMode
    public let quoteAuthor: String?
    public let samples: [TestSamplePoint]
    public let isPersonalBest: Bool

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        mode: TestMode,
        subValue: Int,
        wordSet: WordSet,
        includePunctuation: Bool,
        includeNumbers: Bool,
        wpm: Double,
        rawWpm: Double,
        accuracy: Double,
        consistency: Double,
        correctChars: Int,
        incorrectChars: Int,
        extraChars: Int,
        missedChars: Int,
        elapsedSeconds: Double,
        surfaceMode: StudioSurfaceMode = .system,
        quoteAuthor: String? = nil,
        samples: [TestSamplePoint],
        isPersonalBest: Bool
    ) {
        self.id = id
        self.timestamp = timestamp
        self.mode = mode
        self.subValue = subValue
        self.wordSet = wordSet
        self.includePunctuation = includePunctuation
        self.includeNumbers = includeNumbers
        self.wpm = wpm
        self.rawWpm = rawWpm
        self.accuracy = accuracy
        self.consistency = consistency
        self.correctChars = correctChars
        self.incorrectChars = incorrectChars
        self.extraChars = extraChars
        self.missedChars = missedChars
        self.elapsedSeconds = elapsedSeconds
        self.surfaceMode = surfaceMode
        self.quoteAuthor = quoteAuthor
        self.samples = samples
        self.isPersonalBest = isPersonalBest
    }

    private enum CodingKeys: String, CodingKey {
        case id, timestamp, mode, subValue, wordSet
        case includePunctuation, includeNumbers
        case wpm, rawWpm, accuracy, consistency
        case correctChars, incorrectChars, extraChars, missedChars
        case elapsedSeconds, surfaceMode, quoteAuthor, samples, isPersonalBest
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        timestamp = try c.decode(Date.self, forKey: .timestamp)
        mode = try c.decode(TestMode.self, forKey: .mode)
        subValue = try c.decode(Int.self, forKey: .subValue)
        wordSet = try c.decode(WordSet.self, forKey: .wordSet)
        includePunctuation = try c.decodeIfPresent(Bool.self, forKey: .includePunctuation) ?? false
        includeNumbers = try c.decodeIfPresent(Bool.self, forKey: .includeNumbers) ?? false
        wpm = try c.decode(Double.self, forKey: .wpm)
        rawWpm = try c.decode(Double.self, forKey: .rawWpm)
        accuracy = try c.decode(Double.self, forKey: .accuracy)
        consistency = try c.decode(Double.self, forKey: .consistency)
        correctChars = try c.decode(Int.self, forKey: .correctChars)
        incorrectChars = try c.decode(Int.self, forKey: .incorrectChars)
        extraChars = try c.decode(Int.self, forKey: .extraChars)
        missedChars = try c.decode(Int.self, forKey: .missedChars)
        elapsedSeconds = try c.decode(Double.self, forKey: .elapsedSeconds)
        // Legacy v1.0 records stored `themeID` instead of `surfaceMode`; default gracefully.
        surfaceMode = try c.decodeIfPresent(StudioSurfaceMode.self, forKey: .surfaceMode) ?? .blackboard
        quoteAuthor = try c.decodeIfPresent(String.self, forKey: .quoteAuthor)
        samples = try c.decodeIfPresent([TestSamplePoint].self, forKey: .samples) ?? []
        isPersonalBest = try c.decodeIfPresent(Bool.self, forKey: .isPersonalBest) ?? false
    }

    public var modeBadge: String {
        switch mode {
        case .time: "time \(subValue)s"
        case .words: "words \(subValue)"
        case .quote: "quote"
        case .zen: "zen"
        }
    }

    public var pbKey: String {
        "\(mode.rawValue)-\(subValue)-\(wordSet.rawValue)"
    }
}

public struct CadencePreferences: Codable, Sendable, Equatable {
    // Atelier Astra canonical surface defaults: Match macOS + 100% Frosted
    public var surfaceMode: StudioSurfaceMode = .system
    public var isTranslucentGlass: Bool = true
    public var translucencyLevel: Double = 1.0
    public var subtleMotionEnabled: Bool = true
    public var hasCompletedOnboarding: Bool = false

    // Typing studio settings
    public var mode: TestMode = .time
    public var timeLimit: Int = 30
    public var wordLimit: Int = 25
    public var wordSet: WordSet = .english200
    public var includePunctuation: Bool = false
    public var includeNumbers: Bool = false
    public var allowCapitals: Bool = true
    public var switchProfile: SwitchSoundProfile = .thock
    public var soundVolume: Double = 0.74
    public var isSoundEnabled: Bool = true
    public var smoothCaret: Bool = true
    public var caretStyle: CaretStyle = .line
    public var paceCaretMode: PaceCaretMode = .personalBest
    public var paceTargetWPM: Int = 80
    public var fontScale: FontScalePreset = .classic
    public var showLiveWPM: Bool = true
    public var blindMode: Bool = false
    public var stopOnError: Bool = false

    public init() {}

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        surfaceMode = try c.decodeIfPresent(StudioSurfaceMode.self, forKey: .surfaceMode) ?? .system
        // Upgrading from v1.0 without translucencyLevel defaults to canonical 100% Frosted.
        if let storedLevel = try c.decodeIfPresent(Double.self, forKey: .translucencyLevel) {
            translucencyLevel = min(1.0, max(0.0, storedLevel))
            isTranslucentGlass = try c.decodeIfPresent(Bool.self, forKey: .isTranslucentGlass) ?? true
        } else {
            translucencyLevel = 1.0
            isTranslucentGlass = true
        }
        subtleMotionEnabled = try c.decodeIfPresent(Bool.self, forKey: .subtleMotionEnabled) ?? true
        // Upgrade-safe: existing preferences.json files without this key skip onboarding.
        hasCompletedOnboarding = try c.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? true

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
        showLiveWPM = try c.decodeIfPresent(Bool.self, forKey: .showLiveWPM) ?? true
        blindMode = try c.decodeIfPresent(Bool.self, forKey: .blindMode) ?? false
        stopOnError = try c.decodeIfPresent(Bool.self, forKey: .stopOnError) ?? false
    }
}
