import Foundation
import OSLog

enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.santiV.TripSplit"

    static let app = Logger(
        subsystem: subsystem,
        category: "app"
    )
    static let persistence = Logger(
        subsystem: subsystem,
        category: "persistence"
    )
    static let domain = Logger(
        subsystem: subsystem,
        category: "domain"
    )
    static let ui = Logger(
        subsystem: subsystem,
        category: "ui"
    )
}
