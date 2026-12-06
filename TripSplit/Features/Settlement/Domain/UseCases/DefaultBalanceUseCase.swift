import Foundation
import OSLog

final class DefaultBalanceUseCase: BalanceUseCaseProtocol {
    private let expenseRepository: any ExpenseRepositoryProtocol
    private let settlementRepository: any SettlementRepositoryProtocol

    init(
        expenseRepository: any ExpenseRepositoryProtocol,
        settlementRepository: any SettlementRepositoryProtocol
    ) {
        self.expenseRepository = expenseRepository
        self.settlementRepository = settlementRepository
    }

    func calculateBalances(for tripId: UUID) async throws -> [Debt] {
        let loadedExpenses = try await expenseRepository.fetchExpenses(tripId: tripId)
        let loadedSettlements = try await settlementRepository.fetchSettlements(tripId: tripId)

        let debts = BalanceCalculator.makeDebts(expenses: loadedExpenses, settlements: loadedSettlements)
        AppLogger.domain.debug("Calculated \(debts.count, privacy: .public) balances")
        return debts
    }
}
