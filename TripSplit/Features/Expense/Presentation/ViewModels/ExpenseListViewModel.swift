import Foundation
import Observation

@Observable
final class ExpenseListViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let expenseUseCase: any ExpenseUseCaseProtocol
    private let participantUseCase: any ParticipantUseCaseProtocol

    // MARK: - State

    private(set) var state: LoadState<[Expense]> = .idle
    private(set) var participants: [Participant] = []

    /// One-shot alert message for load and delete failures.
    var errorMessage: String?

    var expenses: [Expense] {
        state.value ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    // MARK: - Init

    init(
        tripId: UUID,
        expenseUseCase: any ExpenseUseCaseProtocol,
        participantUseCase: any ParticipantUseCaseProtocol
    ) {
        self.tripId = tripId
        self.expenseUseCase = expenseUseCase
        self.participantUseCase = participantUseCase
    }

    // MARK: - Actions

    func load() async {
        await fetchExpenses(showLoading: true)
    }

    func refresh() async {
        await fetchExpenses(showLoading: false)
    }

    func delete(_ expense: Expense) async {
        errorMessage = nil

        do {
            try await expenseUseCase.deleteExpense(id: expense.id)
            state = .loaded(expenses.filter { $0.id != expense.id })
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .expensesDelete
            )
        }
    }

    // MARK: - Formatting

    func payerName(for expense: Expense) -> String {
        participants.first {
            $0.id == expense.paidByParticipantId
        }?.name ?? String(localized: AppStrings.expensesUnknownPayer)
    }

    func formattedAmount(for expense: Expense) -> String {
        let amount = Decimal(expense.amountCents) / Decimal(100)
        return amount.formatted(.currency(code: expense.currencyCode))
    }

    func formattedDate(for expense: Expense) -> String {
        expense.occurredAt.formatted(
            .dateTime.month(.abbreviated).day().year()
        )
    }

    // MARK: - Private Methods

    private func fetchExpenses(showLoading: Bool) async {
        let previousState = state
        if showLoading {
            state = .loading
        }
        errorMessage = nil

        do {
            let loadedExpenses = try await expenseUseCase.fetchExpenses(tripId: tripId)
            participants = try await participantUseCase.fetchParticipants(tripId: tripId)
            state = .loaded(loadedExpenses)
        } catch is CancellationError {
            state = previousState
        } catch {
            // A failed silent refresh keeps the expenses already on screen.
            state = showLoading ? .failed(AppError.from(error)) : previousState
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .expensesLoad
            )
        }
    }
}
