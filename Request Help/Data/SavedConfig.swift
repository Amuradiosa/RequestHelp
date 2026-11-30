import Foundation
import HelpDomain

/// Saves the last good config to a file and loads it on launch.
nonisolated struct SavedConfig {
    var fileURL = URL.applicationSupportDirectory.appending(path: "SavedConfig.json")

    func save(_ data: Data) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: fileURL, options: .atomic)
    }

    func load() -> HelpConfig? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return ConfigValidator.validate(data)
    }
}
