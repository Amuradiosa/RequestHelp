import Foundation
import HelpDomain
import Testing
@testable import Request_Help

@MainActor
struct ConfigStoreTests {
    let bundledData = BundledConfig.data!   // version 7
    let tempSavedConfig = SavedConfig(fileURL: FileManager.default.temporaryDirectory.appending(path: "\(UUID()).json"))

    // Brief, requirement 7: "Show the bundled ... config straight away".
    @Test func startsWithBundledConfigWhenNothingSaved() async {
        let store = ConfigStore(service: MockConfigService(responses: []), savedConfig: tempSavedConfig)
        #expect(await store.current?.version == 7)
    }

    // Brief, requirement 7: "Show the ... last saved config straight away".
    @Test func startsWithLastSavedConfig() async throws {
        let saved = MockConfigService(responses: [MockResponse(configData: bundledData, version: 9)])
        try tempSavedConfig.save(try await saved.fetchConfig())
        let store = ConfigStore(service: MockConfigService(responses: []), savedConfig: tempSavedConfig)
        #expect(await store.current?.version == 9)
    }

    // Brief, use case "Older refresh finishes last": v8 after a short delay, v6 after a longer one,
    // both started together -> stays on v8, v6 ignored as older.
    @Test func olderRefreshFinishingLastIsIgnored() async {
        let service = MockConfigService(responses: [
            MockResponse(configData: bundledData, version: 8, delay: .milliseconds(100)),
            MockResponse(configData: bundledData, version: 6, delay: .milliseconds(300)),
        ])
        let store = ConfigStore(service: service, savedConfig: tempSavedConfig)

        async let first = store.refresh()
        async let second = store.refresh()
        let outcomes = await [first, second]

        #expect(await store.current?.version == 8)
        #expect(outcomes.contains { if case .applied(version: 8) = $0 { true } else { false } })
        #expect(outcomes.contains { if case .ignoredAsOlder(version: 6) = $0 { true } else { false } })
        #expect(tempSavedConfig.load()?.version == 8)
    }

    // Brief, requirement 7: "a corrupt or invalid config must never replace the last good one".
    @Test(arguments: [
        "{ not json",
        #"{ "version": 9, "defaultLanguage": "fr", "strings": { "en": { "title": "Request help" } } }"#,
    ])
    func corruptOrInvalidRefreshKeepsLastGoodConfig(json: String) async {
        let service = MockConfigService(responses: [MockResponse(configData: Data(json.utf8))])
        let store = ConfigStore(service: service, savedConfig: tempSavedConfig)

        let outcome = await store.refresh()

        guard case .rejected = outcome else {
            Issue.record("Expected rejected, got \(String(describing: outcome))")
            return
        }
        #expect(await store.current?.version == 7)
        #expect(tempSavedConfig.load() == nil)
    }
}
