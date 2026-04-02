import OSLog

extension Logger {
    static let app = Logger(subsystem: AppConfiguration.bundleIdentifier, category: "app")
    static let clipboard = Logger(subsystem: AppConfiguration.bundleIdentifier, category: "clipboard")
    static let persistence = Logger(subsystem: AppConfiguration.bundleIdentifier, category: "persistence")
}
