import Foundation
@testable import TripSplit

@MainActor
final class TripRepositorySpy: TripRepositoryProtocol {
    // MARK: - Stubbed Data

    var trips: [Trip] = []

    // MARK: - Error Injection

    var fetchError: Error?
    var saveError: Error?
    var deleteError: Error?

    // MARK: - Call Counts

    private(set) var fetchCallCount = 0
    private(set) var saveCallCount = 0
    private(set) var deleteCallCount = 0

    // MARK: - TripRepositoryProtocol

    func fetchTrips() async throws -> [Trip] {
        fetchCallCount += 1

        if let fetchError {
            throw fetchError
        }

        return trips
    }

    func saveTrip(_ trip: Trip) async throws {
        saveCallCount += 1

        if let saveError {
            throw saveError
        }

        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[index] = trip
        } else {
            trips.append(trip)
        }
    }

    func deleteTrip(id: UUID) async throws {
        deleteCallCount += 1

        if let deleteError {
            throw deleteError
        }

        guard let index = trips.firstIndex(where: { $0.id == id }) else {
            throw MockRepositoryError.notFound
        }

        trips.remove(at: index)
    }
}
