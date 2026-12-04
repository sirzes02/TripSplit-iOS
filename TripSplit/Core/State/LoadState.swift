import Foundation

enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(AppError)

    var value: Value? {
        guard case let .loaded(value) = self else { return nil }
        return value
    }

    var error: AppError? {
        guard case let .failed(error) = self else { return nil }
        return error
    }

    var isLoading: Bool {
        if case .loading = self {
            return true
        }

        return false
    }
}
