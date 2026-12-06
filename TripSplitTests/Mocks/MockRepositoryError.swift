import Foundation

enum MockRepositoryError: LocalizedError {
    case fetchFailed
    case saveFailed
    case deleteFailed
    case notFound

    var errorDescription: String? {
        switch self {
        case .fetchFailed:
            "Fetch failed"
        case .saveFailed:
            "Save failed"
        case .deleteFailed:
            "Delete failed"
        case .notFound:
            "Not found"
        }
    }
}
