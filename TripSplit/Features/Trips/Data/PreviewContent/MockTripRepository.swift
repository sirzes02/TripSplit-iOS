//
//  MockTripRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

@MainActor
final class MockTripRepository: TripRepositoryProtocol {
    private var trips: [Trip]
        
    init(trips: [Trip] = []) {
        self.trips = trips
    }
    
    func fetchTrips() async throws -> [Trip] {
        trips
    }
    
    func saveTrip(_ trip: Trip) async throws {
        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[index] = trip
        } else {
            trips.append(trip)
        }
    }
    
    func deleteTrip(id: UUID) async throws {
        trips.removeAll { $0.id == id }
    }
}
