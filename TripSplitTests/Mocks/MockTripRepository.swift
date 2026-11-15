//
//  MockTripRepository.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
@testable import TripSplit

@MainActor
final class MockTripRepository: TripRepositoryProtocol {
    var trips: [Trip] = []

    var fetchError: Error?
    var saveError: Error?
    var deleteError: Error?

    private(set) var fetchCallCount = 0
    private(set) var saveCallCount = 0
    private(set) var deleteCallCount = 0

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

enum MockRepositoryError: LocalizedError {
    case fetchFailed
    case saveFailed
    case deleteFailed
    case notFound

    var errorDescription: String? {
        switch self {
        case .fetchFailed:
            "Fetch failed"
        case .saveFailed:
            "Save failed"
        case .deleteFailed:
            "Delete failed"
        case .notFound:
            "Trip not found"
        }
    }
}
