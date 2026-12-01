//
//  LocalSettlementRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation
import SwiftData

@MainActor
final class LocalSettlementRepository: SettlementRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchSettlements(tripId: UUID) async throws -> [Settlement] {
        let descriptor = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.paidAt, order: .reverse)]
        )

        return try context.fetch(descriptor).compactMap(SettlementMapper.toDomain)
    }

    func saveSettlement(_ settlement: Settlement) async throws {
        let tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == settlement.tripId }
        )

        guard let trip = try context.fetch(tripDescriptor).first else {
            throw RepositoryError.notFound
        }

        guard
            let fromParticipant = trip.participants.first(where: {
                $0.id == settlement.fromParticipantId
            }),
            let toParticipant = trip.participants.first(where: {
                $0.id == settlement.toParticipantId
            })
        else {
            throw RepositoryError.notFound
        }

        let descriptor = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.id == settlement.id }
        )

        let entity: SettlementEntity

        if let existing = try context.fetch(descriptor).first {
            entity = existing
            entity.amountCents = settlement.amountCents
            entity.currencyCode = settlement.currencyCode
            entity.paidAt = settlement.paidAt
            entity.note = settlement.note
            entity.fromParticipant = fromParticipant
            entity.toParticipant = toParticipant
        } else {
            entity = SettlementMapper.toEntity(
                settlement,
                trip: trip,
                fromParticipant: fromParticipant,
                toParticipant: toParticipant
            )
            context.insert(entity)
        }

        try context.save()
    }

    func deleteSettlement(id: UUID) async throws {
        let descriptor = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.id == id }
        )

        guard let settlement = try context.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }

        context.delete(settlement)
        try context.save()
    }
}
