import Foundation

public struct HelpConfig: Decodable {
    public let version: Int
    public let defaultLanguage: String?
    public let helpUrl: String?
    public let supportPhone: String?
    public let apps: [PartnerApp]
    public let strings: [String: [String: String]]
    public let features: Features

    public struct PartnerApp: Decodable {
        public let bundleId: String?
        public let urlScheme: String?
        public let appStoreId: String?
        public let isHelpApp: Bool

        enum CodingKeys: String, CodingKey {
            case bundleId, urlScheme, appStoreId, isHelpApp
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            bundleId = try container.decodeIfPresent(String.self, forKey: .bundleId).flatMap(missingIfBlankOrNull)
            urlScheme = try container.decodeIfPresent(String.self, forKey: .urlScheme).flatMap(missingIfBlankOrNull)
            appStoreId = try container.decodeIfPresent(String.self, forKey: .appStoreId).flatMap(missingIfBlankOrNull)
            isHelpApp = try container.decodeIfPresent(Bool.self, forKey: .isHelpApp) ?? false
        }
    }

    public struct Features: Decodable {
        public let requestHelp: Bool

        enum CodingKeys: String, CodingKey {
            case requestHelp
        }

        init(requestHelp: Bool) {
            self.requestHelp = requestHelp
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            requestHelp = try container.decodeIfPresent(Bool.self, forKey: .requestHelp) ?? true
        }
    }

    enum CodingKeys: String, CodingKey {
        case version, defaultLanguage, helpUrl, supportPhone, apps, strings, features
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 0
        defaultLanguage = try container.decodeIfPresent(String.self, forKey: .defaultLanguage).flatMap(missingIfBlankOrNull)
        helpUrl = try container.decodeIfPresent(String.self, forKey: .helpUrl).flatMap(missingIfBlankOrNull)
        supportPhone = try container.decodeIfPresent(String.self, forKey: .supportPhone).flatMap(missingIfBlankOrNull)
        apps = try container.decodeIfPresent([PartnerApp].self, forKey: .apps) ?? []
        strings = (try container.decodeIfPresent([String: [String: String]].self, forKey: .strings) ?? [:])
            .mapValues { $0.compactMapValues(missingIfBlankOrNull) }
        features = try container.decodeIfPresent(Features.self, forKey: .features) ?? Features(requestHelp: true)
    }
}

/// Blank values and the string "null" count as missing.
func missingIfBlankOrNull(_ value: String) -> String? {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty || trimmed == "null" ? nil : value
}
