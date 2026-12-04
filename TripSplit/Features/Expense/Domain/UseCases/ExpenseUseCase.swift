import Foundation

@MainActor
protocol ExpenseUseCaseProtocol {
    func fetchExpenses(tripId: UUID) async throws -> [Expense]
    func saveExpense(_ expense: Expense, receiptData: Data?) async throws
    func deleteExpense(id: UUID) async throws
    func fetchReceiptData(attachmentId: UUID) throws -> Data
}

@MainActor
final class DefaultExpenseUseCase: ExpenseUseCaseProtocol {
    private let repository: any ExpenseRepositoryProtocol

    init(repository: any ExpenseRepositoryProtocol) {
        self.repository = repository
    }

    func fetchExpenses(tripId: UUID) async throws -> [Expense] {
        try await repository.fetchExpenses(tripId: tripId)
    }

    func saveExpense(_ expense: Expense, receiptData: Data?) async throws {
        try await repository.saveExpense(expense, receiptData: receiptData)
    }

    func deleteExpense(id: UUID) async throws {
        try await repository.deleteExpense(id: id)
    }

    func fetchReceiptData(attachmentId: UUID) throws -> Data {
        try repository.fetchReceiptData(attachmentId: attachmentId)
    }
}
