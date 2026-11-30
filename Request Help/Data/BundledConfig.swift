import Foundation
import HelpDomain

/// The config that ships inside the app bundle.
nonisolated enum BundledConfig {
    static var data: Data? {
        guard let url = Bundle.main.url(forResource: "BundledConfig", withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    static func load() -> HelpConfig? {
        guard let data else { return nil }
        return ConfigValidator.validate(data)
    }
}
