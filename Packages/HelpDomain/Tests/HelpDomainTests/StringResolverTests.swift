import Foundation
import Testing
@testable import HelpDomain

struct StringResolverTests {

    // Brief, use case "Spanish device": all text in Spanish, except Install app in English (missing key).
    @Test func spanishDeviceUsesSpanishAndFallsBackForMissingKey() throws {
        let resolver = StringResolver(config: try decode(sampleConfigJSON), preferredLanguages: ["es"])
        #expect(resolver.string("title") == "Solicitar ayuda")
        #expect(resolver.string("installButton") == "Install app")
    }

    // Brief, use case "French device": all text in defaultLanguage (missing language).
    @Test func frenchDeviceUsesDefaultLanguage() throws {
        let resolver = StringResolver(config: try decode(sampleConfigJSON), preferredLanguages: ["fr"])
        #expect(resolver.string("title") == "Request help")
        #expect(resolver.string("installButton") == "Install app")
    }

    // Brief, requirement 5: "Use the first of the device's preferred languages that the config has."
    @Test func firstPreferredLanguageTheConfigHasIsUsed() throws {
        let resolver = StringResolver(config: try decode(sampleConfigJSON), preferredLanguages: ["fr", "es", "en"])
        #expect(resolver.string("title") == "Solicitar ayuda")
    }

    // Brief, requirement 5: "Never show a raw key or an empty label."
    @Test func keyMissingEverywhereHasNoText() throws {
        let resolver = StringResolver(config: try decode(sampleConfigJSON), preferredLanguages: ["es"])
        #expect(resolver.string("unknownKey") == nil)
    }
}
