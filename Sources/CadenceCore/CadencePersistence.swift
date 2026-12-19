import Foundation

public final class CadencePersistence: Sendable {
    private let historyURL: URL
    private let prefsURL: URL
    public let isCaptureIsolated: Bool

    public init(directory: URL? = nil, isCaptureIsolated: Bool = false) {
        self.isCaptureIsolated = isCaptureIsolated
        let folder: URL
        if let directory {
            folder = directory
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSTemporaryDirectory())
            folder = appSupport.appendingPathComponent("Cadence", isDirectory: true)
        }
        if !isCaptureIsolated {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        self.historyURL = folder.appendingPathComponent("history.json")
        self.prefsURL = folder.appendingPathComponent("preferences.json")
    }

    public func loadHistory() -> [TestResultRecord] {
        guard !isCaptureIsolated else { return [] }
        guard let data = try? Data(contentsOf: historyURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([TestResultRecord].self, from: data)) ?? []
    }

    public func saveHistory(_ records: [TestResultRecord]) {
        guard !isCaptureIsolated else { return }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(records) else { return }
        try? data.write(to: historyURL, options: .atomic)
    }

    public func loadPreferences() -> CadencePreferences {
        guard !isCaptureIsolated else { return CadencePreferences() }
        guard let data = try? Data(contentsOf: prefsURL) else { return CadencePreferences() }
        let decoder = JSONDecoder()
        return (try? decoder.decode(CadencePreferences.self, from: data)) ?? CadencePreferences()
    }

    public func savePreferences(_ prefs: CadencePreferences) {
        guard !isCaptureIsolated else { return }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(prefs) else { return }
        try? data.write(to: prefsURL, options: .atomic)
    }

    public var folderURL: URL {
        historyURL.deletingLastPathComponent()
    }
}
