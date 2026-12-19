import Foundation

public struct QuoteEntry: Sendable, Equatable {
    public let text: String
    public let author: String

    public init(text: String, author: String) {
        self.text = text
        self.author = author
    }
}

public enum WordBank {
    public static let english200: [String] = [
        "the", "be", "of", "and", "a", "to", "in", "he", "have", "it",
        "that", "for", "they", "with", "as", "not", "on", "she", "at", "by",
        "this", "we", "you", "do", "but", "from", "or", "which", "one", "would",
        "all", "will", "there", "say", "who", "make", "when", "can", "more", "if",
        "no", "man", "out", "other", "so", "what", "time", "up", "go", "about",
        "than", "into", "could", "state", "only", "new", "year", "some", "take", "come",
        "these", "know", "see", "use", "get", "like", "then", "first", "any", "work",
        "now", "may", "such", "give", "over", "think", "most", "even", "find", "day",
        "also", "after", "way", "many", "must", "look", "before", "great", "back", "through",
        "long", "where", "much", "should", "well", "people", "down", "own", "just", "because",
        "good", "each", "those", "feel", "seem", "how", "high", "too", "place", "little",
        "world", "very", "still", "nation", "hand", "old", "life", "tell", "write", "become",
        "here", "show", "house", "both", "between", "need", "mean", "call", "develop", "under",
        "last", "right", "move", "thing", "general", "school", "never", "same", "another", "begin",
        "while", "number", "part", "turn", "real", "leave", "might", "want", "point", "form",
        "off", "child", "few", "small", "since", "against", "ask", "late", "home", "interest",
        "large", "person", "end", "open", "public", "follow", "during", "present", "without", "again",
        "hold", "govern", "around", "possible", "head", "consider", "word", "program", "problem", "however",
        "lead", "system", "set", "order", "eye", "plan", "run", "keep", "face", "fact",
        "group", "play", "stand", "increase", "early", "course", "change", "help", "line", "light"
    ]

    public static let englishExtended: [String] = english200 + [
        "rhythm", "cadence", "horizon", "paper", "quiet", "clarity", "moment", "pattern", "signal", "craft",
        "motion", "simple", "subtle", "balance", "surface", "shadow", "lantern", "forest", "harbor", "mirror",
        "river", "breeze", "silver", "velvet", "winter", "autumn", "summer", "spring", "marble", "cedar",
        "quartz", "slate", "ochre", "amber", "mineral", "chalk", "smooth", "steady", "gentle", "bright",
        "narrow", "silent", "deep", "calm", "clear", "crisp", "warm", "fluid", "swift", "focus",
        "breath", "listen", "wander", "gather", "create", "design", "refine", "sculpt", "measure", "compose",
        "connect", "observe", "reflect", "capture", "sustain", "explore", "achieve", "inspire", "imagine", "remember",
        "journey", "chapter", "archive", "compass", "pendulum", "solstice", "eclipse", "drafting", "glacier", "meadow",
        "canyon", "summit", "valley", "island", "garden", "window", "bridge", "station", "library", "studio",
        "ledger", "gallery", "theorem", "concept", "method", "context", "element", "quality", "feature", "process",
        "version", "channel", "network", "machine", "display", "keyboard", "feather", "whisper", "echo", "shimmer",
        "linseed", "graphite", "cotton", "drifting", "floating", "measured", "flowing", "shining", "turning", "resting",
        "morning", "evening", "midnight", "twilight", "daylight", "moonlight", "starlight", "sunlight", "rainfall", "snowfall",
        "mountain", "ocean", "current", "tide", "shore", "beacon", "voyage", "meridian", "zenith", "atelier"
    ]

    public static let codeWords: [String] = [
        "func", "struct", "enum", "protocol", "class", "actor", "async", "await", "return", "guard",
        "let", "var", "const", "final", "static", "private", "public", "import", "export", "default",
        "switch", "case", "break", "continue", "while", "for", "else", "where", "throws", "catch",
        "defer", "inout", "mutating", "override", "extension", "typealias", "associatedtype", "generic",
        "Result", "Optional", "Array", "Dictionary", "String", "Double", "Int", "Bool", "UUID", "Date",
        "map", "filter", "reduce", "compactMap", "flatMap", "forEach", "sorted", "prefix", "suffix",
        "Task", "MainActor", "Sendable", "Observable", "State", "Binding", "View", "GeometryReader",
        "Canvas", "TimelineView", "Animation", "DispatchQueue", "URLSession", "JSONDecoder", "Codable",
        "interface", "Promise", "Record", "Partial", "Readonly", "useEffect", "useState", "useMemo",
        "fn", "impl", "trait", "match", "Option", "Some", "None", "Vec", "HashMap", "Arc", "Mutex",
        "def", "lambda", "yield", "dataclass", "isinstance", "enumerate", "zip", "asyncio", "typing",
        "buffer", "frame", "render", "shader", "sample", "thread", "mutex", "atomic", "socket", "stream",
        "kernel", "cache", "index", "query", "schema", "commit", "branch", "merge", "rebase", "deploy"
    ]

    public static let quotes: [QuoteEntry] = [
        QuoteEntry(
            text: "Simplicity is about subtracting the obvious and adding the meaningful.",
            author: "John Maeda"
        ),
        QuoteEntry(
            text: "Good design is as little design as possible. Less, but better, because it concentrates on the essential aspects.",
            author: "Dieter Rams"
        ),
        QuoteEntry(
            text: "The details are not the details. They make the design.",
            author: "Charles Eames"
        ),
        QuoteEntry(
            text: "Speed is a byproduct of accuracy and calm rhythm. When the hands stop rushing, the words begin to flow.",
            author: "Atelier Astra"
        ),
        QuoteEntry(
            text: "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
            author: "Will Durant"
        ),
        QuoteEntry(
            text: "Perfection is achieved, not when there is nothing more to add, but when there is nothing left to take away.",
            author: "Antoine de Saint-Exupery"
        ),
        QuoteEntry(
            text: "In the midst of winter, I found there was, within me, an invincible summer.",
            author: "Albert Camus"
        ),
        QuoteEntry(
            text: "Attention is the rarest and purest form of generosity.",
            author: "Simone Weil"
        ),
        QuoteEntry(
            text: "Make things as simple as possible, but not simpler.",
            author: "Albert Einstein"
        ),
        QuoteEntry(
            text: "What we observe is not nature itself, but nature exposed to our method of questioning.",
            author: "Werner Heisenberg"
        ),
        QuoteEntry(
            text: "To pay attention, this is our endless and proper work.",
            author: "Mary Oliver"
        ),
        QuoteEntry(
            text: "Stay close to anything that makes you glad you are alive.",
            author: "Hafez"
        ),
        QuoteEntry(
            text: "An instrument should disappear beneath your fingertips until only the thought remains.",
            author: "Horology Principle"
        ),
        QuoteEntry(
            text: "A quiet room, a clear intention, and steady cadence will outpace frantic energy every single day.",
            author: "Atelier Astra"
        ),
        QuoteEntry(
            text: "Programs must be written for people to read, and only incidentally for machines to execute.",
            author: "Harold Abelson"
        ),
        QuoteEntry(
            text: "First, solve the problem. Then, write the code.",
            author: "John Johnson"
        ),
        QuoteEntry(
            text: "The scariest moment is always just before you start. After that, things can only get better.",
            author: "Stephen King"
        ),
        QuoteEntry(
            text: "Nature does not hurry, yet everything is accomplished.",
            author: "Lao Tzu"
        )
    ]

    public static func generateWords(
        count: Int,
        wordSet: WordSet,
        includePunctuation: Bool,
        includeNumbers: Bool,
        allowCapitals: Bool = true
    ) -> [String] {
        guard count > 0 else { return [] }
        let source: [String] = switch wordSet {
        case .english200: english200
        case .englishExtended: englishExtended
        case .code: codeWords
        }

        var result: [String] = []
        result.reserveCapacity(count)
        var lastWord = ""
        var capitalizeNext = includePunctuation && allowCapitals

        for i in 0..<count {
            if includeNumbers && i > 0 && Int.random(in: 0..<10) == 0 {
                let num = String(Int.random(in: 2...999))
                result.append(num)
                lastWord = num
                continue
            }

            var candidate = source.randomElement() ?? "cadence"
            if candidate == lastWord {
                candidate = source.randomElement() ?? "rhythm"
            }
            lastWord = candidate

            if includePunctuation && wordSet != .code {
                if capitalizeNext && allowCapitals {
                    candidate = candidate.prefix(1).uppercased() + candidate.dropFirst()
                    capitalizeNext = false
                }
                let roll = Int.random(in: 0..<18)
                if i == count - 1 {
                    candidate += "."
                } else if roll == 0 {
                    candidate += "."
                    capitalizeNext = allowCapitals
                } else if roll == 1 {
                    candidate += ","
                } else if roll == 2 {
                    candidate += "?"
                    capitalizeNext = allowCapitals
                } else if roll == 3 {
                    candidate += ";"
                } else if roll == 4 {
                    candidate = "\"\(candidate)\""
                }
            }

            if !allowCapitals {
                candidate = candidate.lowercased()
            }

            result.append(candidate)
        }
        return result
    }

    public static func randomQuote(excluding previous: String? = nil) -> QuoteEntry {
        let pool = quotes.filter { $0.text != previous }
        return (pool.isEmpty ? quotes : pool).randomElement() ?? quotes[0]
    }
}
