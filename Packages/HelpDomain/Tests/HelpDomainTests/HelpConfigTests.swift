import Foundation
import Testing
@testable import HelpDomain

struct HelpConfigTests {

    // Brief, requirement 1: the config shape.
    @Test func sampleConfigDecodes() throws {
        let config = try decode(sampleConfigJSON)
        #expect(config.version == 7)
        #expect(config.defaultLanguage == "en")
        #expect(config.helpUrl == "https://example.com/help")
        #expect(config.supportPhone == "+1-555-0100")
        #expect(config.apps.count == 1)
        #expect(config.apps[0].bundleId == "com.example.partner")
        #expect(config.apps[0].urlScheme == "examplepartner://")
        #expect(config.apps[0].appStoreId == "id1234567890")
        #expect(config.apps[0].isHelpApp == true)
        #expect(config.strings["en"]?["title"] == "Request help")
        #expect(config.strings["es"]?["installButton"] == nil)
        #expect(config.features.requestHelp == true)
    }

    // Brief, requirement 4: "Ignore unknown fields and use sensible defaults for missing ones."
    @Test func unknownFieldsAreIgnored() throws {
        let config = try decode(#"{ "defaultLanguage": "en", "unknown": 1, "apps": [ { "bundleId": "com.example.partner", "unknown": 2 } ] }"#)
        #expect(config.defaultLanguage == "en")
        #expect(config.apps[0].bundleId == "com.example.partner")
    }

    @Test func missingFieldsUseDefaults() throws {
        let config = try decode(#"{ "apps": [ {} ] }"#)
        #expect(config.version == 0)
        #expect(config.defaultLanguage == nil)
        #expect(config.helpUrl == nil)
        #expect(config.supportPhone == nil)
        #expect(config.apps[0].isHelpApp == false)
        #expect(config.strings.isEmpty)
        #expect(config.features.requestHelp == true)
        #expect(try decode("{}").apps.isEmpty)
    }

    // Brief, requirement 4: "Blank values and the string "null" count as missing."
    @Test(arguments: ["", "   ", "null"])
    func blankAndNullCountAsMissing(value: String) throws {
        let config = try decode("""
        {
          "defaultLanguage": "\(value)", "helpUrl": "\(value)", "supportPhone": "\(value)",
          "apps": [ { "bundleId": "\(value)", "urlScheme": "\(value)", "appStoreId": "\(value)" } ],
          "strings": { "en": { "title": "\(value)" } }
        }
        """)
        #expect(config.defaultLanguage == nil)
        #expect(config.helpUrl == nil)
        #expect(config.supportPhone == nil)
        #expect(config.apps[0].bundleId == nil)
        #expect(config.apps[0].urlScheme == nil)
        #expect(config.apps[0].appStoreId == nil)
        #expect(config.strings["en"]?["title"] == nil)
    }

    // Brief, requirement 4: "appStoreId is digits, with an optional id prefix."
    @Test(arguments: ["id1234567890", "1234567890"])
    func validAppStoreId(appStoreId: String) throws {
        let config = try decode(#"{ "apps": [ { "appStoreId": "\#(appStoreId)" } ] }"#)
        #expect(config.apps[0].validAppStoreId == appStoreId)
    }

    @Test(arguments: ["idabc", "12a", "id", ""])
    func invalidAppStoreId(appStoreId: String) throws {
        let config = try decode(#"{ "apps": [ { "appStoreId": "\#(appStoreId)" } ] }"#)
        #expect(config.apps[0].validAppStoreId == nil)
    }

    // Brief, requirement 4: "Any URL that isn't https is rejected."
    @Test func httpsHelpUrlIsValid() throws {
        let config = try decode(#"{ "helpUrl": "https://example.com/help" }"#)
        #expect(config.validHelpUrl == URL(string: "https://example.com/help"))
    }

    @Test(arguments: ["http://example.com/help", "ftp://example.com/help", "example.com/help"])
    func nonHttpsHelpUrlIsRejected(helpUrl: String) throws {
        let config = try decode(#"{ "helpUrl": "\#(helpUrl)" }"#)
        #expect(config.validHelpUrl == nil)
    }
}
