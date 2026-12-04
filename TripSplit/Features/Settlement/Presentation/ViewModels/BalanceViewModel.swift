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
    private let expenseRepository: any ExpenseRepositoryProtocol
    private let settlementRepository: any SettlementRepositoryProtocol
    private let participantRepository: any ParticipantRepositoryProtocol

    private(set) var debts: [DebtSummary] = []
    private(set) var isLoading = false
    var errorMessage: String?

    init(dependencies: AppDependencies) {
        expenseRepository = dependencies.expenseRepository
        settlementRepository = dependencies.settlementRepository
        participantRepository = dependencies.participantRepository
    }

    func load(tripId: UUID) async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let expenses = expenseRepository.fetchExpenses(tripId: tripId)
            async let settlements = settlementRepository.fetchSettlements(tripId: tripId)
            async let participants = participantRepository.fetchParticipants(tripId: tripId)

            let (loadedExpenses, loadedSettlements, loadedParticipants) = try await (
                expenses,
                settlements,
                participants
            )
            debts = BalanceCalculator.makeDebts(
                expenses: loadedExpenses,
                settlements: loadedSettlements,
                participants: loadedParticipants
            )
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .balancesLoad
            )
        }
    }
}
