import AppKit
import CadenceCore
import Foundation
import Observation
import SwiftUI

enum TestPhase: Equatable, Sendable {
    case ready
    case running
    case finished
}

@Observable
@MainActor
final class TypingViewModel {
    private static let sidebarCollapsedDefaultsKey = "cadence.sidebarCollapsed"

    // Capture Isolation (prevents --export-screenshots from mutating user config)
    let isCaptureMode: Bool

    // Navigation & Studio Chrome
    var selectedTab: CadenceTab = .type {
        didSet {
            if selectedTab != .type && phase == .running {
                restartTest()
            }
            if selectedTab != .history {
                inspectedHistoryRecord = nil
            }
        }
    }
    var isShowingSettings: Bool = false {
        didSet {
            if isShowingSettings && phase == .running {
                restartTest()
            }
        }
    }
    var isShowingCommandPalette: Bool = false
    var isShowingOnboarding: Bool = false
    var isSidebarCollapsed: Bool = true {
        didSet {
            guard !isCaptureMode else { return }
            UserDefaults.standard.set(isSidebarCollapsed, forKey: Self.sidebarCollapsedDefaultsKey)
        }
    }
    var isTypingChromeDimmed: Bool = false

    // Status Toast + Reversible ⌘Z Undo
    var statusBanner: String?
    private var undoClearedHistoryBackup: [TestResultRecord]?
    private var bannerDismissTask: Task<Void, Never>?

    var canUndoClearHistory: Bool {
        undoClearedHistoryBackup != nil
    }

    // Surface & Motion Preferences (Canonical Atelier Astra defaults)
    var surfaceMode: StudioSurfaceMode = .system {
        didSet { persistPreferences() }
    }
    var isTranslucentGlass: Bool = true {
        didSet { persistPreferences() }
    }
    var translucencyLevel: Double = 1.0 {
        didSet { persistPreferences() }
    }
    var subtleMotionEnabled: Bool = true {
        didSet { persistPreferences() }
    }
    var hasCompletedOnboarding: Bool = false {
        didSet { persistPreferences() }
    }

    // Typing Studio Preferences
    var mode: TestMode = .time {
        didSet {
            persistPreferences()
            restartTest()
        }
    }
    var timeLimit: Int = 30 {
        didSet {
            persistPreferences()
            if mode == .time { restartTest() }
        }
    }
    var wordLimit: Int = 25 {
        didSet {
            persistPreferences()
            if mode == .words { restartTest() }
        }
    }
    var wordSet: WordSet = .english200 {
        didSet {
            persistPreferences()
            if mode == .time || mode == .words { restartTest() }
        }
    }
    var includePunctuation: Bool = false {
        didSet {
            persistPreferences()
            if mode == .time || mode == .words { restartTest() }
        }
    }
    var includeNumbers: Bool = false {
        didSet {
            persistPreferences()
            if mode == .time || mode == .words { restartTest() }
        }
    }
    var allowCapitals: Bool = true {
        didSet {
            persistPreferences()
            if mode != .zen { restartTest() }
        }
    }
    var switchProfile: SwitchSoundProfile = .thock {
        didSet {
            syncAudio()
            persistPreferences()
        }
    }
    var soundVolume: Double = 0.74 {
        didSet {
            syncAudio()
            persistPreferences()
        }
    }
    var isSoundEnabled: Bool = true {
        didSet {
            syncAudio()
            persistPreferences()
        }
    }
    var smoothCaret: Bool = true {
        didSet { persistPreferences() }
    }
    var caretStyle: CaretStyle = .line {
        didSet { persistPreferences() }
    }
    var paceCaretMode: PaceCaretMode = .personalBest {
        didSet { persistPreferences() }
    }
    var paceTargetWPM: Int = 80 {
        didSet { persistPreferences() }
    }
    var fontScale: FontScalePreset = .classic {
        didSet { persistPreferences() }
    }
    var showLiveWPM: Bool = true {
        didSet { persistPreferences() }
    }
    var blindMode: Bool = false {
        didSet { persistPreferences() }
    }
    var stopOnError: Bool = false {
        didSet { persistPreferences() }
    }

    // Active Test State
    var phase: TestPhase = .ready
    var words: [String] = []
    var typedWords: [String] = []
    var currentWordIndex: Int = 0
    var currentInput: String = ""
    var currentQuoteAuthor: String?
    var isMissedWordsPractice: Bool = false

    // Live Telemetry
    var elapsedSeconds: Double = 0.0
    var liveWPM: Double = 0.0
    var liveRawWPM: Double = 0.0
    var liveAccuracy: Double = 100.0
    var keystrokePulse: Double = 0.0

    // Per-Test Accounting
    private var totalKeystrokes: Int = 0
    private var correctKeystrokes: Int = 0
    private var errorsThisSecond: Int = 0
    private var lastSecondKeystrokes: Int = 0
    private var missedWordSet: Set<String> = []
    private var samples: [TestSamplePoint] = []
    var testStartDate: Date?
    private var lastSampledSecond: Int = 0
    private var tickerTask: Task<Void, Never>?

    // Results & History
    var lastResult: TestResultRecord?
    var inspectedHistoryRecord: TestResultRecord?
    var history: [TestResultRecord] = []

    // Internals
    private let audio = MechanicalSoundEngine()
    private let persistence: CadencePersistence
    private var isBootstrapping = true

    var remainingSeconds: Int {
        max(0, timeLimit - Int(elapsedSeconds.rounded(.down)))
    }

    var completedWordsCount: Int {
        currentWordIndex
    }

    var hasMissedWordsToPractice: Bool {
        !missedWordSet.isEmpty
    }

    var activePB: Double? {
        let key = currentPBKey
        return history.filter { $0.pbKey == key }.map(\.wpm).max()
    }

    var currentPBKey: String {
        let sub: Int = switch mode {
        case .time: timeLimit
        case .words: wordLimit
        case .quote: 0
        case .zen: 0
        }
        return "\(mode.rawValue)-\(sub)-\(wordSet.rawValue)"
    }

    var averageWPM: Double {
        guard !history.isEmpty else { return 0 }
        let recent = history.prefix(20)
        return recent.reduce(0.0) { $0 + $1.wpm } / Double(recent.count)
    }

    var averageAccuracy: Double {
        guard !history.isEmpty else { return 100 }
        let recent = history.prefix(20)
        return recent.reduce(0.0) { $0 + $1.accuracy } / Double(recent.count)
    }

    var bestOverallWPM: Double {
        history.map(\.wpm).max() ?? 0
    }

    var effectivePaceWPM: Double? {
        guard mode != .zen else { return nil }
        switch paceCaretMode {
        case .off:
            return nil
        case .personalBest:
            if let pb = activePB, pb >= 15 { return pb }
            if bestOverallWPM >= 15 { return bestOverallWPM }
            return Double(paceTargetWPM)
        case .average:
            if averageWPM >= 15 { return averageWPM }
            return Double(paceTargetWPM)
        case .custom:
            return Double(max(20, min(220, paceTargetWPM)))
        }
    }

    var paceLabel: String {
        guard let wpm = effectivePaceWPM else { return "OFF" }
        let rounded = Int(wpm.rounded())
        switch paceCaretMode {
        case .off: return "OFF"
        case .personalBest: return activePB != nil ? "PB \(rounded)" : "TARGET \(rounded)"
        case .average: return averageWPM >= 15 ? "AVG \(rounded)" : "TARGET \(rounded)"
        case .custom: return "\(rounded) WPM"
        }
    }

    init(isCaptureMode: Bool = CommandLine.arguments.contains("--export-screenshots")) {
        self.isCaptureMode = isCaptureMode
        self.persistence = CadencePersistence(isCaptureIsolated: isCaptureMode)

        let prefs = persistence.loadPreferences()
        self.surfaceMode = prefs.surfaceMode
        self.isTranslucentGlass = prefs.isTranslucentGlass
        self.translucencyLevel = prefs.translucencyLevel
        self.subtleMotionEnabled = prefs.subtleMotionEnabled
        self.hasCompletedOnboarding = prefs.hasCompletedOnboarding

        self.mode = prefs.mode
        self.timeLimit = prefs.timeLimit
        self.wordLimit = prefs.wordLimit
        self.wordSet = prefs.wordSet
        self.includePunctuation = prefs.includePunctuation
        self.includeNumbers = prefs.includeNumbers
        self.allowCapitals = prefs.allowCapitals
        self.switchProfile = prefs.switchProfile
        self.soundVolume = prefs.soundVolume
        self.isSoundEnabled = prefs.isSoundEnabled
        self.smoothCaret = prefs.smoothCaret
        self.caretStyle = prefs.caretStyle
        self.paceCaretMode = prefs.paceCaretMode
        self.paceTargetWPM = prefs.paceTargetWPM
        self.fontScale = prefs.fontScale
        self.showLiveWPM = prefs.showLiveWPM
        self.blindMode = prefs.blindMode
        self.stopOnError = prefs.stopOnError

        self.history = persistence.loadHistory()

        if !isCaptureMode,
           let savedCollapsed = UserDefaults.standard.object(forKey: Self.sidebarCollapsedDefaultsKey) as? Bool {
            self.isSidebarCollapsed = savedCollapsed
        } else {
            // Canonical Atelier Astra default: compact 74pt collapsed icon rail
            self.isSidebarCollapsed = true
        }

        self.isShowingOnboarding = !isCaptureMode && !prefs.hasCompletedOnboarding
        self.isBootstrapping = false

        syncAudio()
        generateNewTest()
    }

    // MARK: - Surface & Studio Actions

    func toggleSurfaceMode(currentlyDark: Bool) {
        surfaceMode = currentlyDark ? .paper : .blackboard
    }

    func toggleSidebar() {
        withAnimation(.spring(response: 0.26, dampingFraction: 0.86)) {
            isSidebarCollapsed.toggle()
        }
    }

    func toggleTranslucentGlass() {
        withAnimation(.easeOut(duration: 0.18)) {
            isTranslucentGlass.toggle()
        }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        isShowingOnboarding = false
    }

    func replayOnboarding() {
        isShowingSettings = false
        isShowingCommandPalette = false
        isShowingOnboarding = true
    }

    func cyclePaceCaretMode() {
        let all = PaceCaretMode.allCases
        if let idx = all.firstIndex(of: paceCaretMode) {
            paceCaretMode = all[(idx + 1) % all.count]
        }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func showBanner(_ message: String, undoHistory: [TestResultRecord]? = nil, duration: Double = 3.2) {
        bannerDismissTask?.cancel()
        statusBanner = message
        undoClearedHistoryBackup = undoHistory
        bannerDismissTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(Int(duration * 1000)))
            guard !Task.isCancelled, let self else { return }
            withAnimation(.easeOut(duration: 0.20)) {
                self.statusBanner = nil
                self.undoClearedHistoryBackup = nil
            }
        }
    }

    // MARK: - Persistence & Audio

    private func persistPreferences() {
        guard !isBootstrapping, !isCaptureMode else { return }
        var prefs = CadencePreferences()
        prefs.surfaceMode = surfaceMode
        prefs.isTranslucentGlass = isTranslucentGlass
        prefs.translucencyLevel = translucencyLevel
        prefs.subtleMotionEnabled = subtleMotionEnabled
        prefs.hasCompletedOnboarding = hasCompletedOnboarding
        prefs.mode = mode
        prefs.timeLimit = timeLimit
        prefs.wordLimit = wordLimit
        prefs.wordSet = wordSet
        prefs.includePunctuation = includePunctuation
        prefs.includeNumbers = includeNumbers
        prefs.allowCapitals = allowCapitals
        prefs.switchProfile = switchProfile
        prefs.soundVolume = soundVolume
        prefs.isSoundEnabled = isSoundEnabled
        prefs.smoothCaret = smoothCaret
        prefs.caretStyle = caretStyle
        prefs.paceCaretMode = paceCaretMode
        prefs.paceTargetWPM = paceTargetWPM
        prefs.fontScale = fontScale
        prefs.showLiveWPM = showLiveWPM
        prefs.blindMode = blindMode
        prefs.stopOnError = stopOnError
        persistence.savePreferences(prefs)
    }

    private func syncAudio() {
        audio.configure(profile: switchProfile, volume: soundVolume, enabled: isSoundEnabled)
    }

    func previewSwitchSound() {
        audio.playKeystroke(kind: .alpha, keyHint: "f")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.11) { [weak self] in
            self?.audio.playKeystroke(kind: .alpha, keyHint: "j")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in
            self?.audio.playKeystroke(kind: .space, keyHint: " ")
        }
    }

    func notifyPointerMoved() {
        if isTypingChromeDimmed {
            withAnimation(.easeOut(duration: 0.22)) {
                isTypingChromeDimmed = false
            }
        }
    }

    // MARK: - Test Lifecycle

    func generateNewTest(keepSameWords: Bool = false, customWords: [String]? = nil) {
        tickerTask?.cancel()
        tickerTask = nil
        phase = .ready
        isTypingChromeDimmed = false
        currentWordIndex = 0
        currentInput = ""
        elapsedSeconds = 0
        liveWPM = 0
        liveRawWPM = 0
        liveAccuracy = 100
        keystrokePulse = 0
        totalKeystrokes = 0
        correctKeystrokes = 0
        errorsThisSecond = 0
        lastSecondKeystrokes = 0
        samples = []
        testStartDate = nil
        lastSampledSecond = 0
        lastResult = nil

        if let customWords {
            words = customWords
            currentQuoteAuthor = nil
            isMissedWordsPractice = true
            missedWordSet = []
        } else if !keepSameWords {
            isMissedWordsPractice = false
            missedWordSet = []
            switch mode {
            case .time:
                currentQuoteAuthor = nil
                words = WordBank.generateWords(
                    count: max(90, timeLimit * 3),
                    wordSet: wordSet,
                    includePunctuation: includePunctuation,
                    includeNumbers: includeNumbers,
                    allowCapitals: allowCapitals
                )
            case .words:
                currentQuoteAuthor = nil
                words = WordBank.generateWords(
                    count: wordLimit,
                    wordSet: wordSet,
                    includePunctuation: includePunctuation,
                    includeNumbers: includeNumbers,
                    allowCapitals: allowCapitals
                )
            case .quote:
                let prevText = words.joined(separator: " ")
                let entry = WordBank.randomQuote(excluding: prevText)
                let quoteText = allowCapitals ? entry.text : entry.text.lowercased()
                words = quoteText.split(separator: " ").map(String.init)
                currentQuoteAuthor = entry.author
            case .zen:
                currentQuoteAuthor = nil
                words = []
            }
        } else {
            missedWordSet = []
        }

        typedWords = Array(repeating: "", count: words.count)
    }

    func restartTest() {
        generateNewTest(keepSameWords: false)
    }

    func repeatSameTest() {
        generateNewTest(keepSameWords: true)
    }

    func practiceMissedWords() {
        guard !missedWordSet.isEmpty else { return }
        let pool = Array(missedWordSet)
        var drill: [String] = []
        let targetCount = max(16, min(35, pool.count * 3))
        for i in 0..<targetCount {
            drill.append(pool[i % pool.count])
        }
        drill.shuffle()
        generateNewTest(customWords: drill)
    }

    // MARK: - Keystroke Handling (Zero-Latency Local Key Monitor)

    func handleKeyDown(_ event: NSEvent) -> Bool {
        // Never intercept keystrokes while overlays, preferences, or History are open
        guard !isShowingCommandPalette,
              !isShowingOnboarding,
              !isShowingSettings,
              selectedTab == .type
        else { return false }

        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags.contains(.command) {
            return false
        }

        let keyCode = event.keyCode

        // Tab -> instant Monkeytype restart
        if keyCode == 48 {
            restartTest()
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
            return true
        }

        // Escape -> finish zen or restart
        if keyCode == 53 {
            if mode == .zen && phase == .running && (currentWordIndex > 0 || !currentInput.isEmpty) {
                finishTest()
            } else {
                restartTest()
            }
            return true
        }

        // Return while on Results screen -> next test; in Zen mode -> finish/commit
        if keyCode == 36 || keyCode == 76 {
            if phase == .finished {
                restartTest()
                return true
            }
            if mode == .zen && phase == .running && flags.contains(.shift) {
                finishTest()
                return true
            }
            if mode == .zen && phase == .running {
                commitSpaceInZen()
                return true
            }
            return false
        }

        if phase == .finished {
            return false
        }

        // Backspace (keyCode 51)
        if keyCode == 51 {
            if flags.contains(.option) {
                handleDeleteWord()
            } else {
                handleBackspace()
            }
            return true
        }

        guard let chars = event.characters, !chars.isEmpty else { return false }

        if chars == " " {
            handleSpace()
            return true
        }

        guard let scalar = chars.unicodeScalars.first,
              !CharacterSet.controlCharacters.contains(scalar)
        else { return false }

        handleCharacter(chars.first!)
        return true
    }

    private func beginTestIfNeeded() {
        guard phase == .ready else { return }
        phase = .running
        testStartDate = Date()
        lastSampledSecond = 0

        withAnimation(.easeOut(duration: 0.35)) {
            isTypingChromeDimmed = true
        }

        tickerTask?.cancel()
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard !Task.isCancelled, let self, self.phase == .running else { break }
                self.tick()
            }
        }
    }

    private func handleCharacter(_ ch: Character) {
        beginTestIfNeeded()

        if mode == .zen {
            currentInput.append(ch)
            totalKeystrokes += 1
            correctKeystrokes += 1
            pulseKeystroke()
            audio.playKeystroke(kind: .alpha, keyHint: ch)
            updateLiveMetrics()
            return
        }

        guard currentWordIndex < words.count else { return }
        let target = words[currentWordIndex]

        if currentInput.count >= target.count + 12 {
            return
        }

        let targetChars = Array(target)
        let idx = currentInput.count
        let isCorrect = idx < targetChars.count && targetChars[idx] == ch

        if stopOnError && !isCorrect {
            totalKeystrokes += 1
            errorsThisSecond += 1
            missedWordSet.insert(target)
            audio.playKeystroke(kind: .error, keyHint: ch)
            updateLiveMetrics()
            return
        }

        currentInput.append(ch)
        typedWords[currentWordIndex] = currentInput
        totalKeystrokes += 1
        if isCorrect {
            correctKeystrokes += 1
            audio.playKeystroke(kind: .alpha, keyHint: ch)
        } else {
            errorsThisSecond += 1
            missedWordSet.insert(target)
            audio.playKeystroke(kind: .error, keyHint: ch)
        }

        pulseKeystroke()
        updateLiveMetrics()

        if (mode == .words || mode == .quote || isMissedWordsPractice),
           currentWordIndex == words.count - 1,
           currentInput == target {
            finishTest()
        }
    }

    private func handleSpace() {
        if mode == .zen {
            commitSpaceInZen()
            return
        }

        guard phase == .running else { return }
        guard !currentInput.isEmpty else { return }
        guard currentWordIndex < words.count else { return }

        let target = words[currentWordIndex]
        if currentInput != target {
            missedWordSet.insert(target)
        }

        typedWords[currentWordIndex] = currentInput
        totalKeystrokes += 1
        if currentInput == target {
            correctKeystrokes += 1
        }
        audio.playKeystroke(kind: .space, keyHint: " ")
        pulseKeystroke()

        currentWordIndex += 1
        currentInput = ""

        if mode == .time && !isMissedWordsPractice && words.count - currentWordIndex < 40 {
            let more = WordBank.generateWords(
                count: 60,
                wordSet: wordSet,
                includePunctuation: includePunctuation,
                includeNumbers: includeNumbers,
                allowCapitals: allowCapitals
            )
            words.append(contentsOf: more)
            typedWords.append(contentsOf: Array(repeating: "", count: more.count))
        }

        updateLiveMetrics()

        if currentWordIndex >= words.count {
            finishTest()
        }
    }

    private func commitSpaceInZen() {
        guard !currentInput.isEmpty else { return }
        words.append(currentInput)
        typedWords.append(currentInput)
        currentWordIndex += 1
        currentInput = ""
        totalKeystrokes += 1
        correctKeystrokes += 1
        audio.playKeystroke(kind: .space, keyHint: " ")
        pulseKeystroke()
        updateLiveMetrics()
    }

    private func handleBackspace() {
        if !currentInput.isEmpty {
            currentInput.removeLast()
            if mode != .zen && currentWordIndex < typedWords.count {
                typedWords[currentWordIndex] = currentInput
            }
            audio.playKeystroke(kind: .backspace)
            updateLiveMetrics()
            return
        }

        if mode != .zen && currentWordIndex > 0 {
            let prevIndex = currentWordIndex - 1
            if typedWords[prevIndex] != words[prevIndex] {
                currentWordIndex = prevIndex
                currentInput = typedWords[prevIndex]
                audio.playKeystroke(kind: .backspace)
                updateLiveMetrics()
            }
        }
    }

    private func handleDeleteWord() {
        if !currentInput.isEmpty {
            currentInput = ""
            if mode != .zen && currentWordIndex < typedWords.count {
                typedWords[currentWordIndex] = ""
            }
            audio.playKeystroke(kind: .backspace)
            updateLiveMetrics()
        } else {
            handleBackspace()
        }
    }

    var testProgress: Double {
        guard phase == .running else { return phase == .finished ? 1.0 : 0.0 }
        switch mode {
        case .time:
            guard timeLimit > 0 else { return 0 }
            return min(1.0, max(0.0, elapsedSeconds / Double(timeLimit)))
        case .words, .quote:
            guard !words.isEmpty else { return 0 }
            let targetLen = max(1, words[min(currentWordIndex, words.count - 1)].count)
            let intra = min(1.0, Double(currentInput.count) / Double(targetLen))
            return min(1.0, max(0.0, (Double(currentWordIndex) + intra) / Double(words.count)))
        case .zen:
            return min(1.0, (elapsedSeconds.truncatingRemainder(dividingBy: 60.0)) / 60.0)
        }
    }

    private func pulseKeystroke() {
        keystrokePulse = min(1.0, keystrokePulse + 0.35)
    }

    // MARK: - Live Tick & Results Computation

    private func tick() {
        guard let start = testStartDate, phase == .running else { return }
        elapsedSeconds = Date().timeIntervalSince(start)
        keystrokePulse = max(0.0, keystrokePulse * 0.78)
        updateLiveMetrics()

        let wholeSecond = Int(elapsedSeconds.rounded(.down))
        if wholeSecond > lastSampledSecond && wholeSecond >= 1 {
            lastSampledSecond = wholeSecond
            let deltaKeys = max(0, totalKeystrokes - lastSecondKeystrokes)
            lastSecondKeystrokes = totalKeystrokes
            let burstRaw = (Double(deltaKeys) / 5.0) * 60.0
            let smoothRaw = samples.isEmpty ? burstRaw : (samples.last!.rawWpm * 0.35 + burstRaw * 0.65)
            samples.append(
                TestSamplePoint(
                    second: wholeSecond,
                    wpm: liveWPM,
                    rawWpm: max(0, smoothRaw),
                    errors: errorsThisSecond
                )
            )
            errorsThisSecond = 0
        }

        if mode == .time && !isMissedWordsPractice && elapsedSeconds >= Double(timeLimit) {
            elapsedSeconds = Double(timeLimit)
            finishTest()
        }
    }

    private func updateLiveMetrics() {
        let stats = TypingMetrics.computeCharBreakdown(
            mode: mode,
            words: words,
            typedWords: typedWords,
            currentWordIndex: currentWordIndex,
            currentInput: currentInput,
            isFinished: phase == .finished
        )
        liveWPM = TypingMetrics.computeWPM(correctChars: stats.correct, elapsedSeconds: elapsedSeconds)
        liveRawWPM = TypingMetrics.computeRawWPM(totalKeystrokes: totalKeystrokes, elapsedSeconds: elapsedSeconds)
        liveAccuracy = TypingMetrics.computeAccuracy(correctKeystrokes: correctKeystrokes, totalKeystrokes: totalKeystrokes)
    }

    func finishTest() {
        guard phase == .running else { return }
        tickerTask?.cancel()
        tickerTask = nil
        phase = .finished
        isTypingChromeDimmed = false
        keystrokePulse = 0

        if let start = testStartDate {
            let realElapsed = Date().timeIntervalSince(start)
            elapsedSeconds = (mode == .time && !isMissedWordsPractice) ? Double(timeLimit) : max(0.5, realElapsed)
        }

        updateLiveMetrics()
        let stats = TypingMetrics.computeCharBreakdown(
            mode: mode,
            words: words,
            typedWords: typedWords,
            currentWordIndex: currentWordIndex,
            currentInput: currentInput,
            isFinished: true
        )

        let finalSec = max(1, Int(elapsedSeconds.rounded()))
        if samples.last?.second != finalSec {
            samples.append(
                TestSamplePoint(
                    second: finalSec,
                    wpm: liveWPM,
                    rawWpm: liveRawWPM,
                    errors: errorsThisSecond
                )
            )
        }

        let consistency = TypingMetrics.computeConsistency(from: samples)
        let subVal: Int = switch mode {
        case .time: isMissedWordsPractice ? words.count : timeLimit
        case .words: words.count
        case .quote: words.count
        case .zen: words.count + (currentInput.isEmpty ? 0 : 1)
        }

        let key = currentPBKey
        let prevBest = history.filter { $0.pbKey == key }.map(\.wpm).max() ?? 0
        let isPB = !isMissedWordsPractice && liveWPM > prevBest && liveAccuracy >= 80.0 && stats.correct >= 15

        let record = TestResultRecord(
            id: UUID(),
            timestamp: Date(),
            mode: isMissedWordsPractice ? .words : mode,
            subValue: subVal,
            wordSet: wordSet,
            includePunctuation: includePunctuation,
            includeNumbers: includeNumbers,
            wpm: liveWPM,
            rawWpm: liveRawWPM,
            accuracy: liveAccuracy,
            consistency: consistency,
            correctChars: stats.correct,
            incorrectChars: stats.incorrect,
            extraChars: stats.extra,
            missedChars: stats.missed,
            elapsedSeconds: elapsedSeconds,
            surfaceMode: surfaceMode,
            quoteAuthor: currentQuoteAuthor,
            samples: samples,
            isPersonalBest: isPB
        )

        lastResult = record
        if !isMissedWordsPractice {
            history.insert(record, at: 0)
            if history.count > 200 {
                history = Array(history.prefix(200))
            }
            persistence.saveHistory(history)
        }

        audio.playKeystroke(kind: .finishChime)
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
    }

    // MARK: - History & Utilities

    func personalBest(mode: TestMode, subValue: Int) -> TestResultRecord? {
        history
            .filter { $0.mode == mode && $0.subValue == subValue }
            .max(by: { $0.wpm < $1.wpm })
    }

    func clearHistory() {
        guard !history.isEmpty else { return }
        let backup = history
        history = []
        inspectedHistoryRecord = nil
        persistence.saveHistory([])
        showBanner(
            "Cleared \(backup.count) \(backup.count == 1 ? "session" : "sessions")",
            undoHistory: backup,
            duration: 7.5
        )
    }

    func undoClearHistory() {
        guard let backup = undoClearedHistoryBackup else { return }
        history = backup
        persistence.saveHistory(backup)
        showBanner("Restored \(backup.count) \(backup.count == 1 ? "session" : "sessions")", duration: 2.8)
    }

    func copyResultSummary(_ record: TestResultRecord? = nil) {
        guard let r = record ?? lastResult else { return }
        let text = "Cadence · \(Int(r.wpm.rounded())) WPM · \(Int(r.accuracy.rounded()))% acc · \(Int(r.consistency.rounded()))% cons (\(r.modeBadge))"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        showBanner("Copied result summary to clipboard", duration: 2.2)
    }

    func revealDataFolderInFinder() {
        NSWorkspace.shared.open(persistence.folderURL)
    }
}
