import Foundation
import HelpDomain

/// Built from the config taken when the screen opens. It never watches the store,
/// so a new config only shows the next time the screen opens.
final class RequestHelpViewModel {
    let state: HelpScreenState
    let strings: StringResolver

    init(config: HelpConfig, preferredLanguages: [String] = Locale.preferredLanguages) {
        state = HelpActionSelector.select(config)
        strings = StringResolver(config: config, preferredLanguages: preferredLanguages)
    }
}
