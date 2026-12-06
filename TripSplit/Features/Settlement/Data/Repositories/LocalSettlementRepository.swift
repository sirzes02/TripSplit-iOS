import Foundation
import SwiftData

final class LocalSettlementRepository: SettlementRepositoryProtocol {
    // MARK: - Dependencies

    private let context: ModelContext

    // MARK: - Init

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - SettlementRepositoryProtocol

    func fetchSettlements(tripId: UUID) async throws -> [Settlement] {
        let descriptor = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.paidAt, order: .reverse)]
        )

        return try context.fetch(descriptor).compactMap(SettlementMapper.toDomain)
    }

    func saveSettlement(_ settlement: Settlement) async throws {
        let tripId = settlement.tripId
        var tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == tripId }
        )
        tripDescriptor.fetchLimit = 1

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

        let entity: SettlementEntity

        if let existing = try fetchEntity(id: settlement.id) {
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
        guard let settlement = try fetchEntity(id: id) else {
            throw RepositoryError.notFound
        }

        context.delete(settlement)
        try context.save()
    }

    // MARK: - Private Methods

    private func fetchEntity(id: UUID) throws -> SettlementEntity? {
        var descriptor = FetchDescriptor<SettlementEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1

        return try context.fetch(descriptor).first
    }
}
