import Foundation

public struct HelpConfig: Decodable, Sendable {
    public let version: Int
    public let defaultLanguage: String?
    public let helpUrl: String?
    public let supportPhone: String?
    public let apps: [PartnerApp]
    public let strings: [String: [String: String]]
    public let features: Features

    public struct PartnerApp: Decodable, Sendable {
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

        /// appStoreId is digits, with an optional "id" prefix.
        public var validAppStoreId: String? {
            guard let appStoreId else { return nil }
            let digits = appStoreId.hasPrefix("id") ? appStoreId.dropFirst(2) : Substring(appStoreId)
            return !digits.isEmpty && digits.allSatisfy({ $0.isASCII && $0.isNumber }) ? appStoreId : nil
        }
    }

    public struct Features: Decodable, Sendable {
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

    /// Any URL that isn't https is rejected.
    public var validHelpUrl: URL? {
        guard let helpUrl, let url = URL(string: helpUrl), url.scheme == "https" else { return nil }
        return url
    }
}

/// Blank values and the string "null" count as missing.
func missingIfBlankOrNull(_ value: String) -> String? {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty || trimmed == "null" ? nil : value
}
