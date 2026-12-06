import Foundation
import Observation

@Observable
final class BalanceViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let useCase: any BalanceUseCaseProtocol

    // MARK: - State

    private(set) var state: LoadState<[DebtSummary]> = .idle

    /// One-shot alert message for load failures.
    var errorMessage: String?

    var debts: [DebtSummary] {
        state.value ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    // MARK: - Init

    init(tripId: UUID, useCase: any BalanceUseCaseProtocol) {
        self.tripId = tripId
        self.useCase = useCase
    }

    // MARK: - Actions

    func load() async {
        state = .loading
        errorMessage = nil

        do {
            let debts = try await useCase.calculateBalances(for: tripId)
            state = .loaded(debts)
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(AppError.from(error))
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .balancesLoad
            )
        }
    }
}
