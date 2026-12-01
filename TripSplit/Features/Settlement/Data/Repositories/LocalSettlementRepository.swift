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
        let tripId = settlement.tripId
        let settlementId = settlement.id
        let tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == tripId }
        )

        guard let trip = try context.fetch(tripDescriptor).first,
              let fromParticipant = trip.participants.first(where: {
                  $0.id == settlement.fromParticipantId
              }),
              let toParticipant = trip.participants.first(where: {
                  $0.id == settlement.toParticipantId
              })
        else {
            throw RepositoryError.notFound
        }

        let settlementDescriptor = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.id == settlementId }
        )

        let entity: SettlementEntity

        if let existing = try context.fetch(settlementDescriptor).first {
            entity = existing
            entity.trip = trip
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
