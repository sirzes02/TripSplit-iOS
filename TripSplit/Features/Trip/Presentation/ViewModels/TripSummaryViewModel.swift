import Foundation
import Observation

@Observable
final class TripSummaryViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let expenseUseCase: any ExpenseUseCaseProtocol
    private let participantUseCase: any ParticipantUseCaseProtocol
    private let settlementUseCase: any SettlementUseCaseProtocol

    // MARK: - State

    private(set) var state: LoadState<TripSummary> = .idle

    /// One-shot alert message for load failures.
    var errorMessage: String?

    var participants: [Participant] {
        state.value?.participants ?? []
    }

    var totalSpent: [TripSummaryTotal] {
        state.value?.totalSpent ?? []
    }

    var recentExpenses: [TripSummaryExpense] {
        state.value?.recentExpenses ?? []
    }

    var debts: [DebtSummary] {
        state.value?.debts ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    // MARK: - Init

    init(
        tripId: UUID,
        expenseUseCase: any ExpenseUseCaseProtocol,
        participantUseCase: any ParticipantUseCaseProtocol,
        settlementUseCase: any SettlementUseCaseProtocol
    ) {
        self.tripId = tripId
        self.expenseUseCase = expenseUseCase
        self.participantUseCase = participantUseCase
        self.settlementUseCase = settlementUseCase
    }

    // MARK: - Actions

    func load() async {
        await fetchSummary(showLoading: true)
    }

    func refresh() async {
        await fetchSummary(showLoading: false)
    }

    // MARK: - Private Methods

    private func fetchSummary(showLoading: Bool) async {
        let previousState = state
        if showLoading {
            state = .loading
        }
        errorMessage = nil

        do {
            let expenses = try await expenseUseCase.fetchExpenses(tripId: tripId)
            let participants = try await participantUseCase.fetchParticipants(tripId: tripId)
            let settlements = try await settlementUseCase.fetchSettlements(tripId: tripId)
            let names = Dictionary(uniqueKeysWithValues: participants.map { ($0.id, $0.name) })

            state = .loaded(
                TripSummary(
                    participants: participants,
                    totalSpent: makeTotals(from: expenses),
                    recentExpenses: makeRecentExpenses(
                        from: expenses,
                        participants: participants
                    ),
                    debts: BalanceCalculator
                        .makeDebts(expenses: expenses, settlements: settlements)
                        .map { DebtSummary(debt: $0, participantNames: names) }
                )
            )
        } catch is CancellationError {
            state = previousState
        } catch {
            // A failed silent refresh keeps the summary already on screen.
            state = showLoading ? .failed(AppError.from(error)) : previousState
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
                        ?? String(localized: AppStrings.expensesUnknownPayer),
                    occurredAt: $0.occurredAt
                )
            }
    }
}
