import Foundation
import Observation

struct DebtSummary: Identifiable {
    let id: String
    let debtorName: String
    let creditorName: String
    let amountCents: Int
    let currencyCode: String
}

@MainActor
@Observable
final class BalanceViewModel {
    private let useCase: any BalanceUseCaseProtocol

    private(set) var debts: [DebtSummary] = []
    private(set) var state: LoadState<[DebtSummary]> = .idle
    private(set) var isLoading = false
    var errorMessage: String?

    init(dependencies: AppDependencies) {
        useCase = dependencies.balanceUseCase
    }

    func load(tripId: UUID) async {
        state = .loading
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let loadedDebts = try await useCase.calculateBalances(for: tripId)
            debts = loadedDebts
            state = .loaded(loadedDebts)
        } catch is CancellationError {
            return
        } catch {
            let appError = AppError.from(error)
            state = .failed(appError)
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .balancesLoad
            )
        }
    }
}
