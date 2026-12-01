//
//  ParticipantViewModel.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ParticipantViewModel {
    private let repository: any ParticipantRepositoryProtocol

    private(set) var participants: [Participant] = []
    private(set) var isLoading = false

    var errorMessage: String?

    init(repository: any ParticipantRepositoryProtocol) {
        self.repository = repository
    }

    func loadParticipants(for tripID: UUID) async {
        isLoading = true

        defer {
            isLoading = false
        }

        await refreshParticipants(for: tripID)
    }

    func refreshParticipants(for tripID: UUID) async {
        errorMessage = nil

        do {
            participants = try await repository.fetchParticipants(tripId: tripID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addParticipant(name: String, email: String?, to tripID: UUID) async {
        let participant = Participant(
            name: name,
            email: email?.isEmpty == true ? nil : email
        )

        do {
            try await repository.addParticipant(
                participant,
                to: tripID
            )
            await loadParticipants(for: tripID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateParticipant(_ participant: Participant, for tripID: UUID) async {
        do {
            try await repository.updateParticipant(participant)
            await loadParticipants(for: tripID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteParticipant(id: UUID, from _: UUID) async {
        do {
            try await repository.deleteParticipant(id: id)
            participants.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
