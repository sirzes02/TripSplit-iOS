import Foundation

enum TripMapper {
    static func toDomain(_ entity: TripEntity) -> Trip {
        Trip(
            id: entity.id,
            name: entity.name,
            destination: entity.destination,
            startDate: entity.startDate,
            endDate: entity.endDate,
            createdAt: entity.createdAt
        )
    }

    static func toEntity(_ trip: Trip) -> TripEntity {
        TripEntity(
            id: trip.id,
            name: trip.name,
            destination: trip.destination,
            startDate: trip.startDate,
            endDate: trip.endDate,
            createdAt: trip.createdAt
        )
    }
}
