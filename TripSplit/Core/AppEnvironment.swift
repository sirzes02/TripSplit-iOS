import Foundation

enum AppEnvironment: Sendable {
    case production
    case preview
    case testing

    var usesInMemoryStore: Bool {
        switch self {
        case .production:
            false
        case .preview, .testing:
            true
        }
    }
}
