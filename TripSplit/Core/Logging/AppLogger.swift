import OSLog

enum AppLogger {
    static let app = Logger(
        subsystem: "com.tripsplit.app",
        category: "app"
    )
    static let persistence = Logger(
        subsystem: "com.tripsplit.app",
        category: "persistence"
    )
    static let domain = Logger(
        subsystem: "com.tripsplit.app",
        category: "domain"
    )
    static let ui = Logger(
        subsystem: "com.tripsplit.app",
        category: "ui"
    )
}
