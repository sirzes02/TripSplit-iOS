import Foundation
import OSLog

@MainActor
protocol BalanceUseCaseProtocol {
    func calculateBalances(for tripId: UUID) async throws -> [DebtSummary]
}

@MainActor
final class DefaultBalanceUseCase: BalanceUseCaseProtocol {
    private let expenseRepository: any ExpenseRepositoryProtocol
    private let settlementRepository: any SettlementRepositoryProtocol
    private let participantRepository: any ParticipantRepositoryProtocol

    init(
        expenseRepository: any ExpenseRepositoryProtocol,
        settlementRepository: any SettlementRepositoryProtocol,
        participantRepository: any ParticipantRepositoryProtocol
    ) {
        self.expenseRepository = expenseRepository
        self.settlementRepository = settlementRepository
        self.participantRepository = participantRepository
    }

    func calculateBalances(for tripId: UUID) async throws -> [DebtSummary] {
        let loadedExpenses = try await expenseRepository.fetchExpenses(tripId: tripId)
        let loadedSettlements = try await settlementRepository.fetchSettlements(tripId: tripId)
        let loadedParticipants = try await participantRepository.fetchParticipants(tripId: tripId)

        let debts = BalanceCalculator.makeDebts(
            expenses: loadedExpenses,
            settlements: loadedSettlements,
            participants: loadedParticipants
        )
        AppLogger.domain.debug("Calculated (debts.count, privacy: .public) balances")
        return debts
    }
}
