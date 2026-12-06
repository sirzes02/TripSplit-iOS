import Foundation

protocol TripUseCaseProtocol {
    func fetchTrips() async throws -> [Trip]
    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int]
    func saveTrip(_ trip: Trip) async throws
    func deleteTrip(id: UUID) async throws
}
