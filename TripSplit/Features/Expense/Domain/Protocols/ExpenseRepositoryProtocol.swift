//
//  ExpenseRepositoryProtocol.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

protocol ExpenseRepositoryProtocol {
    func fetchExpenses(tripId: UUID) async throws -> [Expense]
    func saveExpense(_ expense: Expense, receiptData: Data?) async throws
    func deleteExpense(id: UUID) async throws
    func fetchReceiptData(attachmentId: UUID) throws -> Data
}
