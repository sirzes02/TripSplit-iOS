import Foundation
import SwiftData

final class LocalParticipantRepository: ParticipantRepositoryProtocol {
    // MARK: - Dependencies

    private let context: ModelContext

    // MARK: - Init

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - ParticipantRepositoryProtocol

    func fetchParticipants(tripId: UUID) async throws -> [Participant] {
        let descriptor = FetchDescriptor<ParticipantEntity>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )

        return try context.fetch(descriptor).map(ParticipantMapper.toDomain)
    }

    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int] {
        guard !tripIds.isEmpty else { return [:] }

        var counts: [UUID: Int] = [:]
        for tripId in tripIds {
            let descriptor = FetchDescriptor<ParticipantEntity>(
                predicate: #Predicate { $0.trip?.id == tripId }
            )
            counts[tripId] = try context.fetchCount(descriptor)
        }
        return counts
    }

    func addParticipant(_ participant: Participant, to tripId: UUID) async throws {
        var tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == tripId }
        )
        tripDescriptor.fetchLimit = 1

        guard let trip = try context.fetch(tripDescriptor).first else {
            throw RepositoryError.notFound
        }

        let entity = ParticipantMapper.toEntity(participant, trip: trip)

        context.insert(entity)
        try context.save()
    }

    func updateParticipant(_ participant: Participant) async throws {
        guard let entity = try fetchEntity(id: participant.id) else {
            throw RepositoryError.notFound
        }

        entity.name = participant.name
        entity.email = participant.email

        try context.save()
    }

    func deleteParticipant(id: UUID) async throws {
        guard let entity = try fetchEntity(id: id) else {
            throw RepositoryError.notFound
        }

        guard try !hasFinancialReferences(participantId: id) else {
            throw RepositoryError.participantHasFinancialData
        }

        context.delete(entity)
        try context.save()
    }

    // MARK: - Private Methods

    private func fetchEntity(id: UUID) throws -> ParticipantEntity? {
        var descriptor = FetchDescriptor<ParticipantEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1

        return try context.fetch(descriptor).first
    }

    private func hasFinancialReferences(participantId id: UUID) throws -> Bool {
        let paidExpenses = FetchDescriptor<ExpenseEntity>(
            predicate: #Predicate { $0.paidBy?.id == id }
        )
        if try context.fetchCount(paidExpenses) > 0 {
            return true
        }

        let shares = FetchDescriptor<ExpenseShareEntity>(
            predicate: #Predicate { $0.participant?.id == id }
        )
        if try context.fetchCount(shares) > 0 {
            return true
        }

        let settlements = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.fromParticipant?.id == id || $0.toParticipant?.id == id }
        )
        return try context.fetchCount(settlements) > 0
    }
}
