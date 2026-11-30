import Foundation

/// Fetches the config JSON. No real network: the app uses a mock (RH-4.2).
protocol ConfigService {
    func fetchConfig() async throws -> Data
}
