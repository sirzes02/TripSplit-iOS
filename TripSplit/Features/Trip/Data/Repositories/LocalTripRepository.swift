import Foundation
import SwiftData

final class LocalTripRepository: TripRepositoryProtocol {
    // MARK: - Dependencies

    private let context: ModelContext

    // MARK: - Init

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - TripRepositoryProtocol

    func fetchTrips() async throws -> [Trip] {
        let descriptor = FetchDescriptor<TripEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        return try context.fetch(descriptor).map(TripMapper.toDomain)
    }

    func saveTrip(_ trip: Trip) async throws {
        if let existing = try fetchEntity(id: trip.id) {
            existing.name = trip.name
            existing.destination = trip.destination
            existing.startDate = trip.startDate
            existing.endDate = trip.endDate
        } else {
            context.insert(TripMapper.toEntity(trip))
        }

        try context.save()
    }

    func deleteTrip(id: UUID) async throws {
        guard let entity = try fetchEntity(id: id) else {
            throw RepositoryError.notFound
        }

        context.delete(entity)
        try context.save()
    }

    // MARK: - Private Methods

    private func fetchEntity(id: UUID) throws -> TripEntity? {
        var descriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1

        return try context.fetch(descriptor).first
    }
}
