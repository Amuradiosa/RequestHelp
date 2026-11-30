import Foundation

/// One row of the demo screen's config picker, backed by a JSON file in the app bundle.
enum DemoConfig: CaseIterable {
    case partnerApp, partnerAppNoAppStoreID, helpPage, callSupport, noAction, featureOff, missingTranslation, invalidConfig

    var title: String {
        switch self {
        case .partnerApp: "Partner app"
        case .partnerAppNoAppStoreID: "Partner app, no App Store ID"
        case .helpPage: "Help page"
        case .callSupport: "Call support"
        case .noAction: "No action"
        case .featureOff: "Feature off"
        case .missingTranslation: "Missing translation"
        case .invalidConfig: "Invalid config"
        }
    }

    private var fileName: String {
        switch self {
        case .partnerApp: "PartnerApp"
        case .partnerAppNoAppStoreID: "PartnerAppNoAppStoreID"
        case .helpPage: "HelpPage"
        case .callSupport: "CallSupport"
        case .noAction: "NoAction"
        case .featureOff: "FeatureOff"
        case .missingTranslation: "MissingTranslation"
        case .invalidConfig: "InvalidConfig"
        }
    }

    var data: Data {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url)
        else { return Data() }
        return data
    }
}
