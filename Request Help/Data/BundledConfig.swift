import Foundation
import HelpDomain

/// The config that ships inside the app bundle.
nonisolated enum BundledConfig {
    static func load() -> HelpConfig? {
        guard let url = Bundle.main.url(forResource: "BundledConfig", withExtension: "json"),
              let data = try? Data(contentsOf: url)
        else { return nil }
        return ConfigValidator.validate(data)
    }
}
