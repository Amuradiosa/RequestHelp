import Foundation
import HelpDomain
import Testing
@testable import Request_Help

/// Records what the view model asks to open, and lets tests decide what succeeds.
@MainActor
final class FakeURLOpener: URLOpening {
    var openSucceeds = true
    var appStorePageLoads = true
    var delay: Duration = .zero
    private(set) var openedURLs: [URL] = []
    private(set) var appStorePageIds: [String] = []

    func open(_ url: URL) async -> Bool {
        openedURLs.append(url)
        try? await Task.sleep(for: delay)
        return openSucceeds
    }

    func openAppStorePage(appStoreId: String) async -> Bool {
        appStorePageIds.append(appStoreId)
        return appStorePageLoads
    }
}

@MainActor
struct RequestHelpViewModelTests {
    let opener = FakeURLOpener()

    func viewModel(_ json: String) -> RequestHelpViewModel {
        RequestHelpViewModel(config: ConfigValidator.validate(Data(json.utf8))!, preferredLanguages: ["en"], opener: opener)
    }

    var partnerAppConfig: String { String(decoding: BundledConfig.data!, as: UTF8.self) }

    // Brief, use case "App installed": the partner app opens.
    @Test func appInstalledOpensPartnerApp() async {
        let viewModel = viewModel(partnerAppConfig)
        await viewModel.buttonTapped()
        #expect(opener.openedURLs == [URL(string: "examplepartner://")!])
        #expect(viewModel.isShowingInstallSheet == false)
    }

    // Brief, use case "App not installed" and requirement 3 "No fallback between actions".
    @Test func appNotInstalledShowsInstallSheetAndOpensNothingElse() async {
        opener.openSucceeds = false
        let viewModel = viewModel(partnerAppConfig)
        await viewModel.buttonTapped()
        #expect(viewModel.isShowingInstallSheet)
        #expect(viewModel.isShowingHelpPage == false)
        #expect(opener.openedURLs == [URL(string: "examplepartner://")!])
    }

    // Brief, use case "App not installed": Install opens the app's App Store page.
    @Test func installOpensAppStorePage() async {
        let viewModel = viewModel(partnerAppConfig)
        await viewModel.installTapped()
        #expect(opener.appStorePageIds == ["id1234567890"])
        #expect(opener.openedURLs.isEmpty)
    }

    // Brief, use case "App Store page fails to load": the App Store app opens instead.
    @Test func appStorePageFailingOpensAppStoreApp() async {
        opener.appStorePageLoads = false
        let viewModel = viewModel(partnerAppConfig)
        await viewModel.installTapped()
        #expect(opener.openedURLs == [URL(string: "itms-apps://apps.apple.com/app/id1234567890")!])
    }

    // Brief, use case "App not installed": the App Store home without an ID.
    @Test func installWithoutAppStoreIdOpensAppStoreHome() async {
        let viewModel = viewModel(#"""
        { "defaultLanguage": "en", "strings": { "en": {} },
          "apps": [ { "bundleId": "com.example.partner", "urlScheme": "examplepartner://", "isHelpApp": true } ] }
        """#)
        await viewModel.installTapped()
        #expect(opener.appStorePageIds.isEmpty)
        #expect(opener.openedURLs == [URL(string: "itms-apps://apps.apple.com")!])
    }

    // Brief, use case "Help page": page opens inside the app.
    @Test func helpPageOpensInsideTheApp() async {
        let viewModel = viewModel(#"{ "defaultLanguage": "en", "strings": { "en": {} }, "helpUrl": "https://example.com/help" }"#)
        await viewModel.buttonTapped()
        #expect(viewModel.isShowingHelpPage)
        #expect(viewModel.helpPageURL == URL(string: "https://example.com/help"))
        #expect(opener.openedURLs.isEmpty)
    }

    // Brief, use case "Call support": the dialer opens.
    @Test func callSupportOpensDialer() async {
        let viewModel = viewModel(#"{ "defaultLanguage": "en", "strings": { "en": {} }, "supportPhone": "+1-555-0100" }"#)
        await viewModel.buttonTapped()
        #expect(opener.openedURLs == [URL(string: "tel:+1-555-0100")!])
    }

    // Brief, requirement 8 and use case "Repeated taps": several fast taps open the app once.
    @Test func repeatedTapsOpenOnce() async {
        opener.delay = .milliseconds(100)
        let viewModel = viewModel(partnerAppConfig)
        async let first: Void = viewModel.buttonTapped()
        async let second: Void = viewModel.buttonTapped()
        async let third: Void = viewModel.buttonTapped()
        _ = await (first, second, third)
        #expect(opener.openedURLs.count == 1)
    }

    // Brief, requirement 8: taps while the help page is showing are ignored.
    @Test func tapsWhileHelpPageIsShowingAreIgnored() async {
        let viewModel = viewModel(#"{ "defaultLanguage": "en", "strings": { "en": {} }, "helpUrl": "https://example.com/help" }"#)
        await viewModel.buttonTapped()
        await viewModel.buttonTapped()
        #expect(viewModel.isShowingHelpPage)
        #expect(opener.openedURLs.isEmpty)
    }
}
