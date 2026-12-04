//
//  ExpenseListViewModel.swift
//  TripSplit
//
//  Created by Santiago Varela on 4/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ExpenseListViewModel {
    private let expenseUseCase: any ExpenseUseCaseProtocol
    private let participantUseCase: any ParticipantUseCaseProtocol

    private(set) var expenses: [Expense] = []
    private(set) var participants: [Participant] = []
    private(set) var isLoading = false

    var errorMessage: String?

    init(dependencies: AppDependencies) {
        expenseUseCase = dependencies.expenseUseCase
        participantUseCase = dependencies.participantUseCase
    }

    func loadExpenses(for tripId: UUID) async {
        isLoading = true
        defer { isLoading = false }

        await refreshExpenses(for: tripId)
    }

    func refreshExpenses(for tripId: UUID) async {
        errorMessage = nil

        do {
            expenses = try await expenseUseCase.fetchExpenses(tripId: tripId)
            participants = try await participantUseCase.fetchParticipants(
                tripId: tripId
            )
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .expensesLoad
            )
        }
    }

    func deleteExpense(_ expense: Expense) async {
        errorMessage = nil

        do {
            try await expenseUseCase.deleteExpense(id: expense.id)
            expenses.removeAll { $0.id == expense.id }
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .expensesDelete
            )
        }
    }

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
}
