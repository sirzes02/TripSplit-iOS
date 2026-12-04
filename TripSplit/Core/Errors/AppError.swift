import Foundation

enum AppError: LocalizedError, Equatable {
    case persistence(RepositoryError)
    case validation(String)
    case unavailable(String)

    var errorDescription: String? {
        switch self {
        case .persistence:
            String(localized: "Unable to access local data.")
        case let .validation(message), let .unavailable(message):
            message
        }
    }

    static func from(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }

        if let repositoryError = error as? RepositoryError {
            return .persistence(repositoryError)
        }

        return .unavailable(String(localized: "An unexpected error occurred."))
    }
}
