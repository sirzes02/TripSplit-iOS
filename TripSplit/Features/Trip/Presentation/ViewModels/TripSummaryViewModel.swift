import Foundation
import Observation

struct TripSummaryTotal: Identifiable {
    let currencyCode: String
    let amountCents: Int

    var id: String {
        currencyCode
    }
}

struct TripSummaryExpense: Identifiable {
    let id: UUID
    let description: String
    let amountCents: Int
    let currencyCode: String
    let payerName: String
    let occurredAt: Date
}

@MainActor
@Observable
final class TripSummaryViewModel {
    private let expenseRepository: any ExpenseRepositoryProtocol
    private let participantRepository: any ParticipantRepositoryProtocol
    private let settlementRepository: any SettlementRepositoryProtocol

    private(set) var participants: [Participant] = []
    private(set) var totalSpent: [TripSummaryTotal] = []
    private(set) var recentExpenses: [TripSummaryExpense] = []
    private(set) var debts: [DebtSummary] = []
    private(set) var isLoading = false
    var errorMessage: String?

    init(dependencies: AppDependencies) {
        expenseRepository = dependencies.expenseRepository
        participantRepository = dependencies.participantRepository
        settlementRepository = dependencies.settlementRepository
    }

    func load(tripId: UUID) async {
        isLoading = true
        defer { isLoading = false }

        errorMessage = nil

        do {
            async let loadedExpenses = expenseRepository.fetchExpenses(tripId: tripId)
            async let loadedParticipants = participantRepository.fetchParticipants(tripId: tripId)
            async let loadedSettlements = settlementRepository.fetchSettlements(tripId: tripId)

            let (expenses, participants, settlements) = try await (
                loadedExpenses,
                loadedParticipants,
                loadedSettlements
            )

            self.participants = participants
            totalSpent = makeTotals(from: expenses)
            recentExpenses = makeRecentExpenses(
                from: expenses,
                participants: participants
            )
            debts = BalanceCalculator.makeDebts(
                expenses: expenses,
                settlements: settlements,
                participants: participants
            )
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsLoad
            )
        }
    }

    private func makeTotals(from expenses: [Expense]) -> [TripSummaryTotal] {
        let totals = expenses.reduce(into: [String: Int]()) { totals, expense in
            totals[expense.currencyCode, default: 0] += expense.amountCents
        }

        return totals
            .map { TripSummaryTotal(currencyCode: $0.key, amountCents: $0.value) }
            .sorted { $0.currencyCode < $1.currencyCode }
    }

    private func makeRecentExpenses(
        from expenses: [Expense],
        participants: [Participant]
    ) -> [TripSummaryExpense] {
        let names = Dictionary(uniqueKeysWithValues: participants.map { ($0.id, $0.name) })

        return expenses
            .sorted { $0.occurredAt > $1.occurredAt }
            .prefix(3)
            .map {
                TripSummaryExpense(
                    id: $0.id,
                    description: $0.description,
                    amountCents: $0.amountCents,
                    currencyCode: $0.currencyCode,
                    payerName: names[$0.paidByParticipantId]
                        ?? String(localized: "expenses.list.unknownPayer"),
                    occurredAt: $0.occurredAt
                )
            }
    }
}
