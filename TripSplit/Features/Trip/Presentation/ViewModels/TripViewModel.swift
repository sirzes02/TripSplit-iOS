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
    private(set) var isLoading = false
    private(set) var isSaving = false

    var errorMessage: String?

    init(
        repository: any TripRepositoryProtocol,
        participantRepository: (any ParticipantRepositoryProtocol)? = nil
    ) {
        self.repository = repository
        self.participantRepository = participantRepository
    }

    func loadTrips() async {
        await fetchTrips(showLoading: true)
    }

    func refreshTrips() async {
        await fetchTrips(showLoading: false)
    }

    func participantCount(for tripId: UUID) -> Int {
        participantCounts[tripId, default: 0]
    }

    func formattedDateRange(for trip: Trip) -> String {
        let format = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return "\(trip.startDate.formatted(format)) – \(trip.endDate.formatted(format))"
    }

    func createTrip(_ trip: Trip) async -> Bool {
        await save(trip)
    }

    func updateTrip(_ trip: Trip) async -> Bool {
        await save(trip)
    }

    func deleteTrip(_ trip: Trip) async {
        do {
            try await repository.deleteTrip(id: trip.id)
            trips.removeAll { $0.id == trip.id }
            participantCounts[trip.id] = nil
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsDelete
            )
        }
    }

    private func fetchTrips(showLoading: Bool) async {
        if showLoading {
            isLoading = true
        }
        defer {
            if showLoading {
                isLoading = false
            }
        }

        errorMessage = nil

        do {
            let fetchedTrips = try await repository.fetchTrips()
            trips = fetchedTrips
            await loadParticipantCounts()
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsLoad
            )
        }
    }

    private func loadParticipantCounts() async {
        guard let participantRepository else {
            participantCounts = [:]
            return
        }

        do {
            participantCounts = try await participantRepository.fetchParticipantCounts(
                for: Set(trips.map(\.id))
            )
        } catch is CancellationError {
            return
        } catch {
            participantCounts = Dictionary(
                uniqueKeysWithValues: trips.map { ($0.id, 0) }
            )
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsLoad
            )
        }
    }

    private func save(_ trip: Trip) async -> Bool {
        guard !isSaving else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            try await repository.saveTrip(trip)
            await fetchTrips(showLoading: false)
            return true
        } catch is CancellationError {
            return false
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsSave
            )
            return false
        }
    }
}
