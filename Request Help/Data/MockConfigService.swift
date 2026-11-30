import Foundation

/// One reply from the mock: a config, with a delay, an optional version and a failure you can set.
struct MockResponse {
    var configData: Data
    var version: Int?
    var delay: Duration = .zero
    var fails = false
}

/// Returns configs with a delay, version and failure that can be set from the demo screen.
/// Each fetch uses the next response in the list; the last one is reused.
final class MockConfigService: ConfigService {
    struct FetchFailed: Error {}

    var responses: [MockResponse]

    init(responses: [MockResponse]) {
        self.responses = responses
    }

    func fetchConfig() async throws -> Data {
        guard let response = responses.count > 1 ? responses.removeFirst() : responses.first else {
            throw FetchFailed()
        }
        try await Task.sleep(for: response.delay)
        if response.fails {
            throw FetchFailed()
        }
        guard let version = response.version,
              var json = try JSONSerialization.jsonObject(with: response.configData) as? [String: Any]
        else { return response.configData }
        json["version"] = version
        return try JSONSerialization.data(withJSONObject: json)
    }
}
