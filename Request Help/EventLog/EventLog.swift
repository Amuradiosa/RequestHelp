import Foundation
import Observation

/// Everything the event log can record. Cases carry only a version number,
/// so a URL, phone number or bundle ID can never end up in the log.
enum HelpEvent {
    case refreshApplied(version: Int)
    case refreshIgnoredAsOlder(version: Int)
    case refreshRejected
    case tapIgnored
    case appStorePageFaked

    var message: String {
        switch self {
        case .refreshApplied(let version): "v\(version) applied"
        case .refreshIgnoredAsOlder(let version): "v\(version) ignored, older"
        case .refreshRejected: "refresh rejected, invalid"
        case .tapIgnored: "tap ignored, already opening"
        case .appStorePageFaked: "App Store page faked"
        }
    }
}

/// Event log of refresh outcomes, ignored taps and the faked App Store step.
@Observable
final class EventLog {
    static let shared = EventLog()

    private(set) var entries: [String] = []

    func add(_ event: HelpEvent) {
        let time = Date.now.formatted(date: .omitted, time: .shortened)
        entries.append("\(time) \(event.message)")
    }
}
