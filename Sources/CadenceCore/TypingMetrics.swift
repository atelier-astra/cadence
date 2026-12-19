import Foundation

public struct CharBreakdown: Equatable, Sendable {
    public let correct: Int
    public let incorrect: Int
    public let extra: Int
    public let missed: Int

    public init(correct: Int, incorrect: Int, extra: Int, missed: Int) {
        self.correct = correct
        self.incorrect = incorrect
        self.extra = extra
        self.missed = missed
    }
}

/// Pure, deterministic typing metrics and Ghost Pace Caret math.
public enum TypingMetrics {
    public static func computeCharBreakdown(
        mode: TestMode,
        words: [String],
        typedWords: [String],
        currentWordIndex: Int,
        currentInput: String,
        isFinished: Bool
    ) -> CharBreakdown {
        if mode == .zen {
            let total = words.reduce(0) { $0 + $1.count + 1 } + currentInput.count
            return CharBreakdown(correct: total, incorrect: 0, extra: 0, missed: 0)
        }

        var correct = 0
        var incorrect = 0
        var extra = 0
        var missed = 0

        let lastActive = min(words.count - 1, currentWordIndex)
        guard lastActive >= 0 else {
            return CharBreakdown(correct: 0, incorrect: 0, extra: 0, missed: 0)
        }

        for wIdx in 0...lastActive {
            let target = Array(words[wIdx])
            let typedString: String
            if wIdx == currentWordIndex {
                typedString = currentInput
            } else if wIdx < typedWords.count {
                typedString = typedWords[wIdx]
            } else {
                typedString = ""
            }
            let typed = Array(typedString)
            let isCompletedWord = wIdx < currentWordIndex
                || (wIdx == currentWordIndex && typed.count == target.count && isFinished)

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

            if wIdx < currentWordIndex {
                if typed == target {
                    correct += 1
                } else {
                    incorrect += 1
                }
            }
        }
        return CharBreakdown(correct: correct, incorrect: incorrect, extra: extra, missed: missed)
    }

    public static func computeWPM(correctChars: Int, elapsedSeconds: Double) -> Double {
        let minutes = max(0.015, elapsedSeconds / 60.0)
        return max(0, (Double(correctChars) / 5.0) / minutes)
    }

    public static func computeRawWPM(totalKeystrokes: Int, elapsedSeconds: Double) -> Double {
        let minutes = max(0.015, elapsedSeconds / 60.0)
        return max(0, (Double(totalKeystrokes) / 5.0) / minutes)
    }

    public static func computeAccuracy(correctKeystrokes: Int, totalKeystrokes: Int) -> Double {
        guard totalKeystrokes > 0 else { return 100.0 }
        return min(100.0, max(0.0, (Double(correctKeystrokes) / Double(totalKeystrokes)) * 100.0))
    }

    public static func computeConsistency(from points: [TestSamplePoint]) -> Double {
        let values = points.map(\.rawWpm).filter { $0 > 0 }
        guard values.count >= 2 else { return 100.0 }
        let mean = values.reduce(0, +) / Double(values.count)
        guard mean > 1 else { return 100.0 }
        let variance = values.reduce(0) { $0 + pow($1 - mean, 2) } / Double(values.count)
        let cv = sqrt(variance) / mean
        return max(0, min(100, (1.0 - cv) * 100.0))
    }

    /// Computes translucent canvas tint opacity over behind-window blur per Atelier Astra Design System.
    public static func canvasTintOpacity(isDark: Bool, translucencyLevel level: Double, isTranslucent: Bool) -> Double {
        guard isTranslucent else { return 1.0 }
        let clamped = min(1.0, max(0.0, level))
        return isDark ? max(0.14, 0.96 - 0.80 * clamped) : max(0.22, 0.96 - 0.72 * clamped)
    }

    /// Computes translucent sidebar tint opacity over behind-window blur per Atelier Astra Design System.
    public static func sidebarTintOpacity(isDark: Bool, translucencyLevel level: Double, isTranslucent: Bool) -> Double {
        guard isTranslucent else { return 1.0 }
        let clamped = min(1.0, max(0.0, level))
        return isDark ? max(0.08, 0.90 - 0.80 * clamped) : max(0.16, 0.92 - 0.74 * clamped)
    }
}
