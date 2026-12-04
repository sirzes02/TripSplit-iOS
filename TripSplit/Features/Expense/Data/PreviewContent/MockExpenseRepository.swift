//
//  MockExpenseRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 4/12/26.
//

import Foundation

@MainActor
final class MockExpenseRepository: ExpenseRepositoryProtocol {
    private var expenses: [UUID: Expense]
    private var receiptFiles: [UUID: Data]

    init(
        expenses: [Expense] = [],
        receiptFiles: [UUID: Data] = [:]
    ) {
        self.expenses = Dictionary(
            uniqueKeysWithValues: expenses.map { ($0.id, $0) }
        )
        self.receiptFiles = receiptFiles
    }

    func fetchExpenses(tripId: UUID) async throws -> [Expense] {
        expenses.values
            .filter { $0.tripId == tripId }
            .sorted { $0.occurredAt > $1.occurredAt }
    }

    func saveExpense(_ expense: Expense, receiptData: Data?) async throws {
        expenses[expense.id] = expense

        if let receiptData, let attachmentId = expense.receiptAttachmentId {
            receiptFiles[attachmentId] = receiptData
        }
    }

    func deleteExpense(id: UUID) async throws {
        guard let expense = expenses.removeValue(forKey: id) else {
            throw RepositoryError.notFound
        }

        if let attachmentId = expense.receiptAttachmentId {
            receiptFiles[attachmentId] = nil
        }
    }

    func fetchReceiptData(attachmentId: UUID) throws -> Data {
        guard let data = receiptFiles[attachmentId] else {
            throw RepositoryError.notFound
        }

        return data
    }
}
