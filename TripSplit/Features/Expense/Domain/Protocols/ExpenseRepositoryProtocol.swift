//
//  ExpenseRepositoryProtocol.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

@MainActor
protocol ExpenseRepositoryProtocol {
    func fetchExpenses(tripId: UUID) async throws -> [Expense]
    func saveExpense(_ expense: Expense) async throws
    func deleteExpense(id: UUID) async throws
}
