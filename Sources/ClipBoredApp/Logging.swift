import OSLog

extension Logger {
    static let app = Logger(subsystem: "com.clipbored.app", category: "app")
    static let clipboard = Logger(subsystem: "com.clipbored.app", category: "clipboard")
    static let persistence = Logger(subsystem: "com.clipbored.app", category: "persistence")
}
