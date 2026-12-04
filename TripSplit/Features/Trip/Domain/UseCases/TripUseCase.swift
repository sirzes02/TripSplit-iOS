import Foundation
import OSLog

@MainActor
protocol TripUseCaseProtocol {
    func fetchTrips() async throws -> [Trip]
    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int]
    func saveTrip(_ trip: Trip) async throws
    func deleteTrip(id: UUID) async throws
}

@MainActor
final class DefaultTripUseCase: TripUseCaseProtocol {
    private let tripRepository: any TripRepositoryProtocol
    private let participantRepository: any ParticipantRepositoryProtocol

    init(
        tripRepository: any TripRepositoryProtocol,
        participantRepository: any ParticipantRepositoryProtocol
    ) {
        self.tripRepository = tripRepository
        self.participantRepository = participantRepository
    }

    func fetchTrips() async throws -> [Trip] {
        AppLogger.domain.debug("Fetching trips")
        let trips = try await tripRepository.fetchTrips()
        AppLogger.domain.debug("Fetched (trips.count, privacy: .public) trips")
        return trips
    }

    func fetchParticipantCounts(
        for tripIds: Set<UUID>
    ) async throws -> [UUID: Int] {
        try await participantRepository.fetchParticipantCounts(for: tripIds)
    }

    func saveTrip(_ trip: Trip) async throws {
        try await tripRepository.saveTrip(trip)
    }

    func deleteTrip(id: UUID) async throws {
        try await tripRepository.deleteTrip(id: id)
    }
}
