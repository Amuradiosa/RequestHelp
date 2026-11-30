import Foundation
import Testing
@testable import HelpDomain

struct HelpActionSelectorTests {

    // Brief, use case "App installed": valid isHelpApp entry -> the partner app.
    @Test func validHelpAppPicksPartnerApp() throws {
        let state = HelpActionSelector.select(try decode(sampleConfigJSON))
        guard case .available(.openPartnerApp(let app)) = state else {
            Issue.record("Expected openPartnerApp, got \(state)")
            return
        }
        #expect(app.bundleId == "com.example.partner")
    }

    // Brief, use case "Help page": no valid app, https helpUrl -> the help page.
    @Test func noValidAppPicksHelpPage() throws {
        let config = try decode(#"""
        {
          "helpUrl": "https://example.com/help", "supportPhone": "+1-555-0100",
          "apps": [ { "bundleId": "com.example.partner", "isHelpApp": false },
                    { "bundleId": "null", "isHelpApp": true } ]
        }
        """#)
        let state = HelpActionSelector.select(config)
        guard case .available(.openHelpPage(let url)) = state else {
            Issue.record("Expected openHelpPage, got \(state)")
            return
        }
        #expect(url == URL(string: "https://example.com/help"))
    }

    // Brief, use case "Call support": only supportPhone -> call support.
    @Test func onlySupportPhonePicksCallSupport() throws {
        let state = HelpActionSelector.select(try decode(#"{ "supportPhone": "+1-555-0100" }"#))
        guard case .available(.callSupport(let phone)) = state else {
            Issue.record("Expected callSupport, got \(state)")
            return
        }
        #expect(phone == "+1-555-0100")
    }

    // Brief, use case "No action": nothing valid -> title and message, no button.
    @Test func nothingValidPicksNoAction() throws {
        let state = HelpActionSelector.select(try decode(#"{ "helpUrl": "http://example.com/help" }"#))
        guard case .available(.none) = state else {
            Issue.record("Expected no action, got \(state)")
            return
        }
    }

    // Brief, use case "Feature off": features.requestHelp false -> Help unavailable.
    @Test func featureOffIsUnavailable() throws {
        let json = sampleConfigJSON.replacingOccurrences(of: #""requestHelp": true"#, with: #""requestHelp": false"#)
        let state = HelpActionSelector.select(try decode(json))
        guard case .unavailable = state else {
            Issue.record("Expected unavailable, got \(state)")
            return
        }
    }
}
