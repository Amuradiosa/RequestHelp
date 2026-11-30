import Foundation

public enum ConfigValidator {
    /// Returns the config, or nil if the JSON is corrupt or its defaultLanguage has no entry in strings.
    public static func validate(_ data: Data) -> HelpConfig? {
        guard let config = try? JSONDecoder().decode(HelpConfig.self, from: data),
              let defaultLanguage = config.defaultLanguage,
              config.strings[defaultLanguage] != nil
        else { return nil }
        return config
    }
}
