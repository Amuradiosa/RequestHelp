import Foundation
import HelpDomain

enum RefreshOutcome {
    case applied(version: Int)
    case ignoredAsOlder(version: Int)
    case rejected
}

/// The only place the current config changes. Refreshes can overlap and finish in any order,
/// but an older version never replaces a newer one, and an invalid config never replaces a good one.
actor ConfigStore {
    private(set) var current: HelpConfig?
    private let service: ConfigService
    private let savedConfig: SavedConfig

    /// Starts with the last saved config, else the bundled one.
    init(service: ConfigService, savedConfig: SavedConfig = SavedConfig()) {
        self.service = service
        self.savedConfig = savedConfig
        current = savedConfig.load() ?? BundledConfig.load()
    }

    /// Fetches, validates, and replaces the current config only if it's valid and not older.
    /// Returns nil if the fetch itself fails.
    func refresh() async -> RefreshOutcome? {
        guard let data = try? await service.fetchConfig() else { return nil }
        guard let config = ConfigValidator.validate(data) else { return .rejected }
        if let current, config.version < current.version {
            return .ignoredAsOlder(version: config.version)
        }
        current = config
        try? savedConfig.save(data)
        return .applied(version: config.version)
    }
}
