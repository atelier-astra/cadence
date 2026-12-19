import AppKit
import CadenceCore
import SwiftUI

/// Deterministic 2× Retina Paper & Blackboard screenshot exporter (`--export-screenshots <dir>`).
/// Runs strictly in capture-isolated mode (zero UserDefaults or disk preference mutations).
@MainActor
enum ScreenshotExporter {
    static func runIfRequested(vm: TypingViewModel) -> Bool {
        let args = CommandLine.arguments
        guard let idx = args.firstIndex(of: "--export-screenshots"),
              args.indices.contains(idx + 1)
        else { return false }

        let outDir = URL(fileURLWithPath: args[idx + 1], isDirectory: true)
        try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

        Task { @MainActor in
            await exportAll(vm: vm, to: outDir)
            NSApp.terminate(nil)
        }
        return true
    }

    private static func exportAll(vm: TypingViewModel, to dir: URL) async {
        let size = NSSize(width: 1000, height: 700)
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.backgroundColor = .clear
        window.isOpaque = false

        let hosting = NSHostingView(rootView: MainView(vm: vm).frame(width: size.width, height: size.height))
        hosting.frame = NSRect(origin: .zero, size: size)
        window.contentView = hosting
        window.orderBack(nil)

        // Populate realistic demo session history & curve
        let sampleCurve: [TestSamplePoint] = [
            TestSamplePoint(second: 1, wpm: 94, rawWpm: 99, errors: 0),
            TestSamplePoint(second: 5, wpm: 106, rawWpm: 112, errors: 1),
            TestSamplePoint(second: 10, wpm: 112, rawWpm: 117, errors: 0),
            TestSamplePoint(second: 15, wpm: 110, rawWpm: 115, errors: 0),
            TestSamplePoint(second: 20, wpm: 115, rawWpm: 121, errors: 1),
            TestSamplePoint(second: 25, wpm: 118, rawWpm: 122, errors: 0),
            TestSamplePoint(second: 30, wpm: 116, rawWpm: 120, errors: 0)
        ]

        let now = Date()
        let demoPB = TestResultRecord(
            timestamp: now.addingTimeInterval(-120),
            mode: .time,
            subValue: 30,
            wordSet: .english200,
            includePunctuation: false,
            includeNumbers: false,
            wpm: 116,
            rawWpm: 120,
            accuracy: 98,
            consistency: 91,
            correctChars: 290,
            incorrectChars: 4,
            extraChars: 1,
            missedChars: 0,
            elapsedSeconds: 30,
            surfaceMode: .paper,
            quoteAuthor: nil,
            samples: sampleCurve,
            isPersonalBest: true
        )

        let demoHistory: [TestResultRecord] = [
            demoPB,
            TestResultRecord(timestamp: now.addingTimeInterval(-900), mode: .words, subValue: 25, wordSet: .english200, includePunctuation: false, includeNumbers: false, wpm: 112, rawWpm: 116, accuracy: 97, consistency: 89, correctChars: 142, incorrectChars: 3, extraChars: 0, missedChars: 0, elapsedSeconds: 15.2, surfaceMode: .paper, samples: sampleCurve, isPersonalBest: true),
            TestResultRecord(timestamp: now.addingTimeInterval(-2400), mode: .time, subValue: 60, wordSet: .englishExtended, includePunctuation: true, includeNumbers: false, wpm: 104, rawWpm: 109, accuracy: 96, consistency: 87, correctChars: 520, incorrectChars: 12, extraChars: 2, missedChars: 1, elapsedSeconds: 60, surfaceMode: .blackboard, samples: sampleCurve, isPersonalBest: true),
            TestResultRecord(timestamp: now.addingTimeInterval(-5200), mode: .time, subValue: 15, wordSet: .english200, includePunctuation: false, includeNumbers: false, wpm: 122, rawWpm: 126, accuracy: 98, consistency: 92, correctChars: 153, incorrectChars: 2, extraChars: 0, missedChars: 0, elapsedSeconds: 15, surfaceMode: .blackboard, samples: sampleCurve, isPersonalBest: true),
            TestResultRecord(timestamp: now.addingTimeInterval(-9100), mode: .words, subValue: 50, wordSet: .code, includePunctuation: false, includeNumbers: false, wpm: 96, rawWpm: 102, accuracy: 95, consistency: 86, correctChars: 318, incorrectChars: 9, extraChars: 1, missedChars: 0, elapsedSeconds: 39.8, surfaceMode: .paper, samples: sampleCurve, isPersonalBest: true),
            TestResultRecord(timestamp: now.addingTimeInterval(-14200), mode: .time, subValue: 30, wordSet: .english200, includePunctuation: false, includeNumbers: false, wpm: 109, rawWpm: 113, accuracy: 97, consistency: 88, correctChars: 272, incorrectChars: 5, extraChars: 0, missedChars: 0, elapsedSeconds: 30, surfaceMode: .paper, samples: sampleCurve, isPersonalBest: false),
            TestResultRecord(timestamp: now.addingTimeInterval(-21000), mode: .words, subValue: 10, wordSet: .english200, includePunctuation: false, includeNumbers: false, wpm: 118, rawWpm: 121, accuracy: 99, consistency: 93, correctChars: 56, incorrectChars: 1, extraChars: 0, missedChars: 0, elapsedSeconds: 5.7, surfaceMode: .blackboard, samples: sampleCurve, isPersonalBest: true),
            TestResultRecord(timestamp: now.addingTimeInterval(-36000), mode: .time, subValue: 120, wordSet: .english200, includePunctuation: false, includeNumbers: false, wpm: 101, rawWpm: 105, accuracy: 96, consistency: 88, correctChars: 1010, incorrectChars: 21, extraChars: 3, missedChars: 2, elapsedSeconds: 120, surfaceMode: .paper, samples: sampleCurve, isPersonalBest: true),
            TestResultRecord(timestamp: now.addingTimeInterval(-54000), mode: .words, subValue: 100, wordSet: .englishExtended, includePunctuation: false, includeNumbers: false, wpm: 99, rawWpm: 104, accuracy: 96, consistency: 86, correctChars: 612, incorrectChars: 14, extraChars: 1, missedChars: 0, elapsedSeconds: 74.1, surfaceMode: .blackboard, samples: sampleCurve, isPersonalBest: true)
        ]

        func capture(_ name: String, dark: Bool) async {
            window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
            hosting.needsLayout = true
            hosting.layoutSubtreeIfNeeded()
            try? await Task.sleep(for: .milliseconds(420))

            // Render crisp 2× Retina PNG (2000 × 1400)
            let scale: CGFloat = 2.0
            let pw = Int(size.width * scale)
            let ph = Int(size.height * scale)
            guard let rep = NSBitmapImageRep(
                bitmapDataPlanes: nil,
                pixelsWide: pw,
                pixelsHigh: ph,
                bitsPerSample: 8,
                samplesPerPixel: 4,
                hasAlpha: true,
                isPlanar: false,
                colorSpaceName: .deviceRGB,
                bytesPerRow: 0,
                bitsPerPixel: 0
            ) else { return }
            rep.size = size
            hosting.cacheDisplay(in: hosting.bounds, to: rep)
            if let png = rep.representation(using: .png, properties: [:]) {
                try? png.write(to: dir.appendingPathComponent(name), options: .atomic)
            }
        }

        func setupTypingDemo() {
            vm.isShowingOnboarding = false
            vm.isShowingCommandPalette = false
            vm.isShowingSettings = false
            vm.isSidebarCollapsed = true
            vm.isTranslucentGlass = true
            vm.translucencyLevel = 1.0
            vm.subtleMotionEnabled = false
            vm.mode = .time
            vm.timeLimit = 30
            vm.wordSet = .english200
            vm.includePunctuation = false
            vm.includeNumbers = false
            vm.allowCapitals = true
            vm.selectedTab = .type
            vm.phase = .running
            vm.isTypingChromeDimmed = false
            vm.paceCaretMode = .custom
            vm.paceTargetWPM = 95
            vm.words = [
                "rhythm", "is", "the", "quiet", "architecture", "of", "speed", "when", "the", "hands",
                "stop", "rushing", "every", "keystroke", "begins", "to", "glide", "across", "the", "paper",
                "with", "calm", "precision", "and", "steady", "clarity", "turning", "thought", "into", "flow"
            ]
            vm.typedWords = Array(repeating: "", count: vm.words.count)
            for i in 0..<8 {
                vm.typedWords[i] = i == 4 ? "architectur" : vm.words[i]
            }
            vm.currentWordIndex = 8
            vm.currentInput = "th"
            vm.testStartDate = Date().addingTimeInterval(-5.1)
            vm.elapsedSeconds = 5.1
            vm.liveWPM = 108
            vm.liveAccuracy = 97
            vm.keystrokePulse = 0.55
            vm.history = demoHistory
        }

        for (prefix, mode, isDark) in [
            ("cadence-paper", StudioSurfaceMode.paper, false),
            ("cadence-blackboard", StudioSurfaceMode.blackboard, true)
        ] {
            // 1. Typing Stage
            withTransaction(Transaction(animation: nil)) {
                setupTypingDemo()
                vm.surfaceMode = mode
            }
            await capture("\(prefix)-type.png", dark: isDark)

            // 2. Results Curve
            withTransaction(Transaction(animation: nil)) {
                vm.surfaceMode = mode
                vm.isShowingSettings = false
                vm.isShowingCommandPalette = false
                vm.selectedTab = .type
                vm.phase = .finished
                vm.lastResult = demoPB
            }
            await capture("\(prefix)-results.png", dark: isDark)

            // 3. History & Personal Bests
            withTransaction(Transaction(animation: nil)) {
                vm.surfaceMode = mode
                vm.isShowingSettings = false
                vm.isShowingCommandPalette = false
                vm.inspectedHistoryRecord = nil
                vm.selectedTab = .history
            }
            await capture("\(prefix)-history.png", dark: isDark)

            // 4. Preferences (with expanded rail so both rail states are showcased!)
            withTransaction(Transaction(animation: nil)) {
                vm.surfaceMode = mode
                vm.isSidebarCollapsed = false
                vm.isShowingCommandPalette = false
                vm.isShowingSettings = true
                vm.subtleMotionEnabled = true
                vm.translucencyLevel = 1.0
            }
            await capture("\(prefix)-settings.png", dark: isDark)
        }

        // 5. Command Palette (Paper)
        withTransaction(Transaction(animation: nil)) {
            setupTypingDemo()
            vm.surfaceMode = .paper
            vm.isSidebarCollapsed = true
            vm.isShowingCommandPalette = true
        }
        await capture("cadence-paper-palette.png", dark: false)
    }
}
