import Foundation
import HelpDomain
import Observation

/// Owns the mock service and the store for the demo screen.
@Observable
final class DemoModel {
    let service: MockConfigService
    let store: ConfigStore
    var selected: DemoConfig?
    var appliedVersion: Int?
    var log: [String] = []

    init() {
        service = MockConfigService(responses: [MockResponse(configData: BundledConfig.data ?? Data())])
        store = ConfigStore(service: service)
    }

    /// Picking a config delivers it through the mock service, so it goes through the same refresh rules.
    func select(_ config: DemoConfig) {
        selected = config
        isOlderRefreshFinishesLastSelected = false
        service.responses = [MockResponse(configData: config.data)]
    }

    var isOlderRefreshFinishesLastSelected = false

    /// "Older refresh finishes last": the mock returns v8 after 1 s, then v6 after 3 s.
    /// Pull to refresh twice quickly: v6 finishes last and is ignored as older.
    func selectOlderRefreshFinishesLast() {
        selected = nil
        isOlderRefreshFinishesLastSelected = true
        service.responses = [
            MockResponse(configData: bundleData("Version8"), delay: .seconds(1)),
            MockResponse(configData: bundleData("Version6"), delay: .seconds(3)),
        ]
    }

    private func bundleData(_ name: String) -> Data {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url)
        else { return Data() }
        return data
    }

    func refresh() async {
        let outcome = await store.refresh()
        appliedVersion = await store.current?.version
        let time = Date.now.formatted(date: .omitted, time: .shortened)
        switch outcome {
        case .applied(let version): log.append("\(time) v\(version) applied")
        case .ignoredAsOlder(let version): log.append("\(time) v\(version) ignored, older")
        case .rejected: log.append("\(time) refresh rejected, invalid")
        case nil: break
        }
    }

    /// The config as it is right now, taken when Request help opens.
    func currentConfig() async -> HelpConfig? {
        await store.current
    }
}
