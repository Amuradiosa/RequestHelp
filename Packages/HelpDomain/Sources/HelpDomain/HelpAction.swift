import Foundation

/// The one action the Request help screen shows.
public enum HelpAction {
    case openPartnerApp(HelpConfig.PartnerApp)
    case openHelpPage(URL)
    case callSupport(String)
    case none
}

public enum HelpScreenState {
    case available(HelpAction)
    case unavailable
}
