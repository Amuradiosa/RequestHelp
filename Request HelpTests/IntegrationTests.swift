import Foundation
import HelpDomain
import Testing
@testable import Request_Help

/// Brief, "What we expect" 3: an integration test that runs loading, refresh, saving and
/// language fallback together with the mock service and a fake URL opener.
@MainActor
struct IntegrationTests {

    @Test func loadingRefreshSavingAndLanguageFallbackTogether() async throws {
        let savedConfig = SavedConfig(fileURL: FileManager.default.temporaryDirectory.appending(path: "\(UUID()).json"))

        // Loading: nothing saved yet, so the store starts with the bundled config (v7).
        let service = MockConfigService(responses: [
            MockResponse(configData: DemoConfig.missingTranslation.data, version: 8),
        ])
        let store = ConfigStore(service: service, savedConfig: savedConfig)
        #expect(await store.current?.version == 7)

        // Refresh: the mock returns v8 (Spanish without installButton), which is applied.
        let outcome = await store.refresh()
        guard case .applied(version: 8) = outcome else {
            Issue.record("Expected v8 applied, got \(String(describing: outcome))")
            return
        }

        // Saving: a new store (as after a relaunch) starts with the saved v8.
        let relaunchedStore = ConfigStore(service: MockConfigService(responses: []), savedConfig: savedConfig)
        let config = try #require(await relaunchedStore.current)
        #expect(config.version == 8)

        // Language fallback: Spanish device gets Spanish text, with Install app in English.
        let opener = FakeURLOpener()
        opener.openSucceeds = false   // partner app not installed
        let viewModel = RequestHelpViewModel(config: config, preferredLanguages: ["es"], opener: opener, eventLog: EventLog())
        #expect(viewModel.title == "Solicitar ayuda")
        #expect(viewModel.buttonTitle == "Abrir la app asociada")

        // The fake URL opener: the app can't be opened, so the install sheet shows.
        await viewModel.buttonTapped()
        #expect(viewModel.isShowingInstallSheet)
        #expect(viewModel.installTitle == "Instala la app asociada")
        #expect(viewModel.installButton == "Install app")
        #expect(opener.openedURLs == [URL(string: "examplepartner://")!])
    }
}
