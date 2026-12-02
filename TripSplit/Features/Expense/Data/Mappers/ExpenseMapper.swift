//
//  ExpenseMapper.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

@MainActor
enum ExpenseMapper {
    static func toDomain(_ entity: ExpenseEntity) -> Expense? {
        guard let tripId = entity.trip?.id, let paidByParticipantId = entity.paidBy?.id else {
            return nil
        }

        return Expense(
            id: entity.id,
            tripId: tripId,
            description: entity.descriptionText,
            amountCents: entity.amountCents,
            currencyCode: entity.currencyCode,
            paidByParticipantId: paidByParticipantId,
            occurredAt: entity.occurredAt,
            createdAt: entity.createdAt,
            receiptAttachmentId: entity.receiptAttachment?.id,
            shares: entity.shares.compactMap(ExpenseShareMapper.toDomain)
        )
    }

    static func toEntity(
        _ expense: Expense,
        trip: TripEntity,
        paidBy: ParticipantEntity
    ) -> ExpenseEntity {
        let entity = ExpenseEntity(
            id: expense.id,
            descriptionText: expense.description,
            amountCents: expense.amountCents,
            currencyCode: expense.currencyCode,
            occurredAt: expense.occurredAt,
            createdAt: expense.createdAt,
            trip: trip,
            paidBy: paidBy
        )

        entity.shares = expense.shares.map { share in
            ExpenseShareMapper.toEntity(
                share,
                expense: entity,
                participant: trip.participants.first { $0.id == share.participantId }
            )
        }

        return entity
    }
}
