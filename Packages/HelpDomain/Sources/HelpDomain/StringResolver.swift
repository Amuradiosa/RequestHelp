import Foundation

public struct StringResolver {
    let config: HelpConfig
    let language: String?

    /// Uses the first of the device's preferred languages that the config has
    /// (compared by language code, so "es-GB" matches "es"), otherwise defaultLanguage.
    public init(config: HelpConfig, preferredLanguages: [String]) {
        self.config = config
        let languageCodes = preferredLanguages.map { String($0.prefix { $0 != "-" }) }
        language = languageCodes.first { config.strings[$0] != nil } ?? config.defaultLanguage
    }

    /// The text for `key`. If it's missing in the chosen language, the defaultLanguage value is used.
    /// Returns nil when there's no value, so the label isn't shown.
    public func string(_ key: String) -> String? {
        if let language, let value = config.strings[language]?[key] {
            return value
        }
        if let defaultLanguage = config.defaultLanguage {
            return config.strings[defaultLanguage]?[key]
        }
        return nil
    }
}
