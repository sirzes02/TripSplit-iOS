//
//  LocalParticipantRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData

@MainActor
final class LocalParticipantRepository: ParticipantRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchParticipants(tripId: UUID) async throws -> [Participant] {
        let descriptor = FetchDescriptor<ParticipantEntity>(
            predicate: #Predicate {
                $0.trip?.id == tripId
            },
            sortBy: [
                SortDescriptor(\.createdAt, order: .forward),
            ]
        )
        let entities = try context.fetch(descriptor)

        return entities.map { ParticipantMapper.toDomain($0) }
    }

    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int] {
        guard !tripIds.isEmpty else { return [:] }

        let entities = try context.fetch(FetchDescriptor<ParticipantEntity>())
        return entities.reduce(
            into: Dictionary(uniqueKeysWithValues: tripIds.map { ($0, 0) })
        ) { counts, participant in
            guard let tripId = participant.trip?.id, tripIds.contains(tripId) else {
                return
            }

            counts[tripId, default: 0] += 1
        }
    }

    func addParticipant(_ participant: Participant, to tripId: UUID) async throws {
        let tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate {
                $0.id == tripId
            }
        )

        guard let trip = try context.fetch(tripDescriptor).first else {
            throw RepositoryError.notFound
        }

        let entity = ParticipantMapper.toEntity(participant, trip: trip)

        context.insert(entity)
        try context.save()
    }

    func updateParticipant(_ participant: Participant) async throws {
        let participantID = participant.id
        let descriptor = FetchDescriptor<ParticipantEntity>(
            predicate: #Predicate {
                $0.id == participantID
            }
        )

        guard let entity = try context.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }

        entity.name = participant.name
        entity.email = participant.email

        try context.save()
    }

    func deleteParticipant(id: UUID) async throws {
        let descriptor = FetchDescriptor<ParticipantEntity>(
            predicate: #Predicate {
                $0.id == id
            }
        )

        guard let entity = try context.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }

        let hasExpenseReferences = try context.fetch(
            FetchDescriptor<ExpenseEntity>()
        ).contains { expense in
            expense.paidBy?.id == id
                || expense.shares.contains { share in
                    share.participant?.id == id
                }
        }
        let hasSettlementReferences = try context.fetch(
            FetchDescriptor<SettlementEntity>()
        ).contains { settlement in
            settlement.fromParticipant?.id == id
                || settlement.toParticipant?.id == id
        }

        guard !hasExpenseReferences, !hasSettlementReferences else {
            throw RepositoryError.participantHasFinancialData
        }

        context.delete(entity)
        try context.save()
    }
}
