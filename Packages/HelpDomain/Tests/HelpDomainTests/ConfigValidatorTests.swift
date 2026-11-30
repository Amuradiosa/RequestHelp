import Foundation
import Testing
@testable import HelpDomain

struct ConfigValidatorTests {

    // Brief, requirement 1: the sample config is valid.
    @Test func sampleConfigIsValid() {
        #expect(ConfigValidator.validate(Data(sampleConfigJSON.utf8)) != nil)
    }

    // Brief, use case "Invalid config": corrupt JSON is rejected.
    @Test func corruptJSONIsRejected() {
        #expect(ConfigValidator.validate(Data("{ not json".utf8)) == nil)
    }

    // Brief, requirement 4: "A config whose defaultLanguage has no entry in strings is invalid."
    @Test func defaultLanguageWithoutStringsIsRejected() {
        let json = #"{ "defaultLanguage": "fr", "strings": { "en": { "title": "Request help" } } }"#
        #expect(ConfigValidator.validate(Data(json.utf8)) == nil)
    }
}
