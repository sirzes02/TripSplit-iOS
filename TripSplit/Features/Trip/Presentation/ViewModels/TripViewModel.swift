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
    private let participantRepository: (any ParticipantRepositoryProtocol)?

    private(set) var trips: [Trip] = []
    private(set) var participantCounts: [UUID: Int] = [:]
    private(set) var isLoading: Bool = false

    var errorMessage: String?

    init(
        repository: any TripRepositoryProtocol,
        participantRepository: (any ParticipantRepositoryProtocol)? = nil
    ) {
        self.repository = repository
        self.participantRepository = participantRepository
    }

    func loadTrips() async {
        isLoading = true

        defer {
            isLoading = false
        }

        await refreshTrips()
    }

    func refreshTrips() async {
        errorMessage = nil

        do {
            trips = try await repository.fetchTrips()
            await loadParticipantCounts()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func participantCount(for tripId: UUID) -> Int {
        participantCounts[tripId, default: 0]
    }

    func formattedDateRange(for trip: Trip) -> String {
        let format = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return "\(trip.startDate.formatted(format)) – \(trip.endDate.formatted(format))"
    }

    private func loadParticipantCounts() async {
        guard let participantRepository else {
            participantCounts = [:]
            return
        }

        var counts: [UUID: Int] = [:]

        for trip in trips {
            do {
                let participants = try await participantRepository.fetchParticipants(
                    tripId: trip.id
                )
                counts[trip.id] = participants.count
            } catch {
                counts[trip.id] = 0
                errorMessage = error.localizedDescription
            }
        }

        participantCounts = counts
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
            trips.removeAll { $0.id == trip.id }
            participantCounts[trip.id] = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
