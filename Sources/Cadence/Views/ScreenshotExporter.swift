import AppKit
import SwiftUI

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
        let size = NSSize(width: 960, height: 660)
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
        window.appearance = NSAppearance(named: .darkAqua)

        let hosting = NSHostingView(rootView: MainView(vm: vm).frame(width: size.width, height: size.height))
        hosting.frame = NSRect(origin: .zero, size: size)
        window.contentView = hosting
        window.orderBack(nil)

        func capture(_ name: String) async {
            hosting.needsLayout = true
            hosting.layoutSubtreeIfNeeded()
            try? await Task.sleep(for: .milliseconds(650))
            if let rep = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds) {
                hosting.cacheDisplay(in: hosting.bounds, to: rep)
                if let png = rep.representation(using: .png, properties: [:]) {
                    try? png.write(to: dir.appendingPathComponent(name), options: .atomic)
                }
            }
        }

        // 1. Typing stage (with mid-flow words typed + live Ghost Pace Caret!)
        withTransaction(Transaction(animation: nil)) {
            vm.themeID = .atelierAstra
            vm.isTranslucentGlass = false
            vm.mode = .time
            vm.timeLimit = 30
            vm.selectedTab = .type
            vm.phase = .running
            vm.isTypingChromeDimmed = false
            vm.paceCaretMode = .custom
            vm.paceTargetWPM = 95
            vm.words = [
                "rhythm", "is", "the", "quiet", "architecture", "of", "speed", "when", "the", "hands",
                "stop", "rushing", "every", "keystroke", "begins", "to", "glide", "across", "the", "glass",
                "with", "calm", "precision", "and", "steady", "clarity", "turning", "thought", "into", "flow"
            ]
            vm.typedWords = Array(repeating: "", count: vm.words.count)
            for i in 0..<8 {
                vm.typedWords[i] = i == 4 ? "architectur" : vm.words[i]
            }
            vm.currentWordIndex = 8
            vm.currentInput = "th"
            vm.testStartDate = Date().addingTimeInterval(-6.2)
            vm.elapsedSeconds = 6.2
            vm.liveWPM = 108
            vm.liveAccuracy = 97
            vm.keystrokePulse = 0.65
        }
        await capture("cadence-type.png")

        // 2. Results curve screen (Serika Dark)
        let sampleCurve: [TestSamplePoint] = [
            TestSamplePoint(second: 1, wpm: 92, rawWpm: 98, errors: 0),
            TestSamplePoint(second: 5, wpm: 104, rawWpm: 112, errors: 1),
            TestSamplePoint(second: 10, wpm: 111, rawWpm: 116, errors: 0),
            TestSamplePoint(second: 15, wpm: 109, rawWpm: 114, errors: 0),
            TestSamplePoint(second: 20, wpm: 115, rawWpm: 121, errors: 1),
            TestSamplePoint(second: 25, wpm: 118, rawWpm: 122, errors: 0),
            TestSamplePoint(second: 30, wpm: 116, rawWpm: 120, errors: 0)
        ]
        let demoResult = TestResultRecord(
            id: UUID(),
            timestamp: Date(),
            mode: .time,
            subValue: 30,
            wordSet: .english200,
            includePunctuation: false,
            includeNumbers: false,
            wpm: 116,
            rawWpm: 120,
            accuracy: 98,
            consistency: 89,
            correctChars: 290,
            incorrectChars: 4,
            extraChars: 1,
            missedChars: 0,
            elapsedSeconds: 30,
            themeID: .serikaDark,
            quoteAuthor: nil,
            samples: sampleCurve,
            isPersonalBest: true
        )
        withTransaction(Transaction(animation: nil)) {
            vm.themeID = .serikaDark
            vm.selectedTab = .type
            vm.phase = .finished
            vm.lastResult = demoResult
        }
        await capture("cadence-results.png")

        // 3. Settings view
        withTransaction(Transaction(animation: nil)) {
            vm.themeID = .orbitalViolet
            vm.selectedTab = .settings
        }
        await capture("cadence-settings.png")
    }
}
