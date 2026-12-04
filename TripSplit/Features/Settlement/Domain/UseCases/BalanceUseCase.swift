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
        async let expenses = expenseRepository.fetchExpenses(tripId: tripId)
        async let settlements = settlementRepository.fetchSettlements(tripId: tripId)
        async let participants = participantRepository.fetchParticipants(tripId: tripId)

        let (loadedExpenses, loadedSettlements, loadedParticipants) = try await (
            expenses,
            settlements,
            participants
        )

        let debts = BalanceCalculator.makeDebts(
            expenses: loadedExpenses,
            settlements: loadedSettlements,
            participants: loadedParticipants
        )
        AppLogger.domain.debug("Calculated (debts.count, privacy: .public) balances")
        return debts
    }
}
