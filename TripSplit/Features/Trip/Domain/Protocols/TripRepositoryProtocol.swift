import Foundation

protocol TripRepositoryProtocol {
    func fetchTrips() async throws -> [Trip]
    func saveTrip(_ trip: Trip) async throws
    func deleteTrip(id: UUID) async throws
}
