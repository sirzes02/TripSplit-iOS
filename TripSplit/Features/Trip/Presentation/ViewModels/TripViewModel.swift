//
//  TripViewModel.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class TripViewModel {
    private let repository: any TripRepositoryProtocol

    private(set) var trips: [Trip] = []
    private(set) var isLoading: Bool = false

    var errorMessage: String?

    init(repository: any TripRepositoryProtocol) {
        self.repository = repository
    }

    func loadTrips() async {
        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            trips = try await repository.fetchTrips()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createTrip(_ trip: Trip) async {
        do {
            try await repository.saveTrip(trip)
            await loadTrips()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateTrip(_ trip: Trip) async {
        do {
            try await repository.saveTrip(trip)
            await loadTrips()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteTrip(_ trip: Trip) async {
        do {
            try await repository.deleteTrip(id: trip.id)
            await loadTrips()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
