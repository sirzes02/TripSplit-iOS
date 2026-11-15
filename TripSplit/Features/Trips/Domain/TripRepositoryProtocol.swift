//
//  TripRepositoryProtocol.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

@MainActor
protocol TripRepositoryProtocol {
    func fetchTrips() async throws -> [Trip]
    func saveTrip(_ trip: Trip) async throws
    func deleteTrip(id: UUID) async throws
}
