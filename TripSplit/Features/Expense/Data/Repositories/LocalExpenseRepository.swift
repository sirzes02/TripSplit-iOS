//
//  LocalExpenseRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation
import SwiftData

@MainActor
final class LocalExpenseRepository: ExpenseRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchExpenses(tripId: UUID) async throws -> [Expense] {
        let descriptor = FetchDescriptor<ExpenseEntity>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )

        return try context.fetch(descriptor).compactMap(ExpenseMapper.toDomain)
    }

    func saveExpense(_ expense: Expense) async throws {
        let tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == expense.tripId }
        )

        guard let trip = try context.fetch(tripDescriptor).first else {
            throw RepositoryError.notFound
        }

        guard let payer = trip.participants.first(where: {
            $0.id == expense.paidByParticipantId
        }) else {
            throw RepositoryError.notFound
        }

        if let existing = try context.fetch(
            FetchDescriptor<ExpenseEntity>(
                predicate: #Predicate { $0.id == expense.id }
            )
        ).first {
            existing.descriptionText = expense.description
            existing.amountCents = expense.amountCents
            existing.currencyCode = expense.currencyCode
            existing.occurredAt = expense.occurredAt
            existing.paidBy = payer

            existing.shares.forEach(context.delete)
            existing.shares = expense.shares.map { share in
                guard let participant = trip.participants.first(where: {
                    $0.id == share.participantId
                }) else {
                    return ExpenseShareEntity(
                        shareBasisPoints: share.shareBasisPoints,
                        amountOwedCents: share.amountOwedCents,
                        expense: existing
                    )
                }

                return ExpenseShareEntity(
                    id: share.id,
                    shareBasisPoints: share.shareBasisPoints,
                    amountOwedCents: share.amountOwedCents,
                    expense: existing,
                    participant: participant
                )
            }
        } else {
            let entity = ExpenseMapper.toEntity(
                expense,
                trip: trip,
                paidBy: payer
            )
            context.insert(entity)
        }

        try context.save()
    }

    func deleteExpense(id: UUID) async throws {
        let descriptor = FetchDescriptor<ExpenseEntity>(
            predicate: #Predicate { $0.id == id }
        )

        guard let expense = try context.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }

        context.delete(expense)
        try context.save()
    }
}
