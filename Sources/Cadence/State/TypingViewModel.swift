import AppKit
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
    // Navigation & Chrome
    var selectedTab: CadenceTab = .type {
        didSet {
            if selectedTab != .type && phase == .running {
                restartTest()
            }
        }
    }
    var isTypingChromeDimmed: Bool = false

    // Preferences
    var themeID: CadenceThemeID = .kyotoSlate {
        didSet { persistPreferences() }
    }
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
    var isTranslucentGlass: Bool = false {
        didSet { persistPreferences() }
    }
    var backdropOpacity: Double = 0.48 {
        didSet { persistPreferences() }
    }
    var desktopBlurEnabled: Bool = true {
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
    var history: [TestResultRecord] = []

    // Internals
    private let audio = MechanicalSoundEngine()
    private let persistence = CadencePersistence()

    var theme: CadenceTheme {
        CadenceTheme.forID(themeID)
    }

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
        guard let wpm = effectivePaceWPM else { return "Off" }
        let rounded = Int(wpm.rounded())
        switch paceCaretMode {
        case .off: return "Off"
        case .personalBest: return activePB != nil ? "PB \(rounded)" : "Target \(rounded)"
        case .average: return averageWPM >= 15 ? "Avg \(rounded)" : "Target \(rounded)"
        case .custom: return "\(rounded) wpm"
        }
    }

    func cyclePaceCaretMode() {
        let all = PaceCaretMode.allCases
        if let idx = all.firstIndex(of: paceCaretMode) {
            paceCaretMode = all[(idx + 1) % all.count]
        }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    init() {
        let prefs = persistence.loadPreferences()
        self.themeID = prefs.themeID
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
        self.isTranslucentGlass = prefs.isTranslucentGlass
        self.backdropOpacity = prefs.backdropOpacity
        self.desktopBlurEnabled = prefs.desktopBlurEnabled
        self.showLiveWPM = prefs.showLiveWPM
        self.blindMode = prefs.blindMode
        self.stopOnError = prefs.stopOnError
        self.history = persistence.loadHistory()

        syncAudio()
        generateNewTest()
    }

    // MARK: - Persistence & Audio

    private func persistPreferences() {
        guard !CommandLine.arguments.contains("--export-screenshots") else { return }
        var prefs = CadencePreferences()
        prefs.themeID = themeID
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
        prefs.isTranslucentGlass = isTranslucentGlass
        prefs.backdropOpacity = backdropOpacity
        prefs.desktopBlurEnabled = desktopBlurEnabled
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

    func toggleTranslucentGlass() {
        withAnimation(.easeInOut(duration: 0.28)) {
            if isTranslucentGlass {
                isTranslucentGlass = false
            } else {
                if backdropOpacity >= 0.99 {
                    backdropOpacity = 0.45
                }
                isTranslucentGlass = true
            }
        }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func setBackdropOpacity(_ value: Double) {
        let clamped = min(1.0, max(0.08, value))
        backdropOpacity = clamped
        if clamped < 0.99 && !isTranslucentGlass {
            isTranslucentGlass = true
        }
    }

    func applyOpacityPreset(opacity: Double, blur: Bool) {
        withAnimation(.easeInOut(duration: 0.28)) {
            backdropOpacity = opacity
            desktopBlurEnabled = blur
            isTranslucentGlass = opacity < 0.99
        }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func notifyPointerMoved() {
        if isTypingChromeDimmed {
            withAnimation(.easeOut(duration: 0.28)) {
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
        guard selectedTab == .type else { return false }

        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        // Let standard Cmd shortcuts pass through to menu bar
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

        // Return while on Results screen -> next test; in Zen mode -> finish test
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

        // Space
        if chars == " " {
            handleSpace()
            return true
        }

        // Printable scalar(s)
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

        withAnimation(.easeOut(duration: 0.45)) {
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

        // Cap extra overflow characters to keep line layout tidy (Monkeytype caps at +12)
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

        // Auto-finish on the exact last character of the final word (Monkeytype behavior for Words & Quote!)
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
        // Ignore leading space on empty word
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

        // Keep time mode supplied with fresh words forever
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

        // Classic Monkeytype: step back to previous word if it had a typo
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

    private func computeCharBreakdown() -> (correct: Int, incorrect: Int, extra: Int, missed: Int) {
        if mode == .zen {
            let total = words.reduce(0) { $0 + $1.count + 1 } + currentInput.count
            return (total, 0, 0, 0)
        }

        var correct = 0
        var incorrect = 0
        var extra = 0
        var missed = 0

        let lastActive = min(words.count - 1, currentWordIndex)
        guard lastActive >= 0 else { return (0, 0, 0, 0) }

        for wIdx in 0...lastActive {
            let target = Array(words[wIdx])
            let typed = Array(wIdx == currentWordIndex ? currentInput : typedWords[wIdx])
            let isCompletedWord = wIdx < currentWordIndex || (wIdx == currentWordIndex && typed.count == target.count && phase == .finished)

            let overlap = min(target.count, typed.count)
            for cIdx in 0..<overlap {
                if typed[cIdx] == target[cIdx] {
                    correct += 1
                } else {
                    incorrect += 1
                }
            }
            if typed.count > target.count {
                extra += typed.count - target.count
            } else if isCompletedWord && typed.count < target.count {
                missed += target.count - typed.count
            }

            // Count space after completed words
            if wIdx < currentWordIndex {
                if typed == target {
                    correct += 1
                } else {
                    incorrect += 1
                }
            }
        }
        return (correct, incorrect, extra, missed)
    }

    private func updateLiveMetrics() {
        let minutes = max(0.015, elapsedSeconds / 60.0)
        let stats = computeCharBreakdown()
        liveWPM = max(0, (Double(stats.correct) / 5.0) / minutes)
        liveRawWPM = max(0, (Double(totalKeystrokes) / 5.0) / minutes)
        liveAccuracy = totalKeystrokes > 0
            ? min(100, max(0, (Double(correctKeystrokes) / Double(totalKeystrokes)) * 100.0))
            : 100.0
    }

    func finishTest() {
        guard phase == .running else { return }
        tickerTask?.cancel()
        tickerTask = nil
        phase = .finished
        isTypingChromeDimmed = false

        if let start = testStartDate {
            let realElapsed = Date().timeIntervalSince(start)
            elapsedSeconds = (mode == .time && !isMissedWordsPractice) ? Double(timeLimit) : max(0.5, realElapsed)
        }

        updateLiveMetrics()
        let stats = computeCharBreakdown()

        // Ensure final sample point exists for short tests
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

        let consistency = computeConsistency(from: samples)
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
            themeID: themeID,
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

    private func computeConsistency(from points: [TestSamplePoint]) -> Double {
        let values = points.map(\.rawWpm).filter { $0 > 0 }
        guard values.count >= 2 else { return 100.0 }
        let mean = values.reduce(0, +) / Double(values.count)
        guard mean > 1 else { return 100.0 }
        let variance = values.reduce(0) { $0 + pow($1 - mean, 2) } / Double(values.count)
        let cv = sqrt(variance) / mean
        return max(0, min(100, (1.0 - cv) * 100.0))
    }

    // MARK: - History & Utilities

    func personalBest(mode: TestMode, subValue: Int) -> TestResultRecord? {
        history
            .filter { $0.mode == mode && $0.subValue == subValue }
            .max(by: { $0.wpm < $1.wpm })
    }

    func clearHistory() {
        history = []
        persistence.saveHistory([])
    }

    func copyLastResultSummary() {
        guard let r = lastResult else { return }
        let text = "Cadence · \(Int(r.wpm.rounded())) WPM · \(Int(r.accuracy.rounded()))% acc · \(Int(r.consistency.rounded()))% cons (\(r.modeBadge))"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func revealDataFolderInFinder() {
        NSWorkspace.shared.open(persistence.folderURL)
    }
}
