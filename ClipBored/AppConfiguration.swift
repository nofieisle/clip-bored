import Foundation

enum AppConfiguration {
    static let appName = "ClipBored"
    static let bundleIdentifier = Bundle.main.bundleIdentifier ?? "io.github.clipbored.app"
    static let historyFilename = "history.json.enc"
    static let maximumHistoryItems = 100
    static let menuPreviewCount = 8
    static let chooserPreviewLength = 160
    static let menuPreviewLength = 80
    static let pollingInterval: TimeInterval = 0.3
    static let retentionPeriod: TimeInterval = 7 * 24 * 60 * 60
    static let pauseDuration: TimeInterval = 10 * 60
    static let customPasteboardMarker = "io.github.clipbored.generated"
    static let keychainService = "\(bundleIdentifier).history-key"
    static let keychainAccount = "default"
    static let onboardingDefaultsKey = "didShowOnboarding"

    static let excludedBundleIdentifiers: Set<String> = [
        "com.1password.1password",
        "com.apple.KeychainAccess",
        "com.apple.Passwords",
        "com.bitwarden.desktop",
        "com.dashlane.dashlanephonefinal",
        "com.lastpass.LastPass",
        "com.microsoft.edgemac",
        "com.passwordwallet.manager",
        "com.roboform.RoboForm",
        "com.secrets.Secrets3",
        "com.tinyspeck.slackmacgap"
    ]
}
