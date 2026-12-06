import Foundation
@testable import TripSplit

@MainActor
final class ExpenseRepositorySpy: ExpenseRepositoryProtocol {
    // MARK: - Stubbed Data

    var expenses: [Expense] = []
    var receiptFiles: [UUID: Data] = [:]

    // MARK: - Error Injection

    var fetchError: Error?
    var saveError: Error?
    var deleteError: Error?

    // MARK: - Call Counts

    private(set) var fetchCallCount = 0
    private(set) var saveCallCount = 0
    private(set) var deleteCallCount = 0
    private(set) var lastSavedReceiptData: Data?

    // MARK: - ExpenseRepositoryProtocol

    func fetchExpenses(tripId: UUID) async throws -> [Expense] {
        fetchCallCount += 1

        if let fetchError {
            throw fetchError
        }

        return expenses.filter { $0.tripId == tripId }
    }

    func saveExpense(_ expense: Expense, receiptData: Data?) async throws {
        saveCallCount += 1
        lastSavedReceiptData = receiptData

        if let saveError {
            throw saveError
        }

        if let index = expenses.firstIndex(where: { $0.id == expense.id }) {
            expenses[index] = expense
        } else {
            expenses.append(expense)
        }
    }

    func deleteExpense(id: UUID) async throws {
        deleteCallCount += 1

        if let deleteError {
            throw deleteError
        }

        guard let index = expenses.firstIndex(where: { $0.id == id }) else {
            throw MockRepositoryError.notFound
        }

        expenses.remove(at: index)
    }

    func fetchReceiptData(attachmentId: UUID) throws -> Data {
        guard let data = receiptFiles[attachmentId] else {
            throw MockRepositoryError.notFound
        }

        return data
    }
}
