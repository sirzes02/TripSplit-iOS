//
//  MockParticipantRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

@MainActor
final class MockParticipantRepository: ParticipantRepositoryProtocol {
    private var participantsByTrip: [UUID: [Participant]]

    init(participants: [Participant] = [], tripId: UUID) {
        participantsByTrip = [tripId: participants]
    }

    func fetchParticipants(tripId: UUID) async throws -> [Participant] {
        participantsByTrip[tripId, default: []]
    }

    func addParticipant(_ participant: Participant, to tripId: UUID) async throws {
        participantsByTrip[tripId, default: []].append(participant)
    }

    func updateParticipant(_ participant: Participant) async throws {
        for tripId in participantsByTrip.keys {
            guard let index = participantsByTrip[tripId]?.firstIndex(where: { $0.id == participant.id }) else {
                continue
            }

            participantsByTrip[tripId]?[index] = participant
            return
        }

        throw RepositoryError.notFound
    }

    func deleteParticipant(id: UUID) async throws {
        for tripId in participantsByTrip.keys {
            guard let index = participantsByTrip[tripId]?.firstIndex(where: { $0.id == id }) else {
                continue
            }

            participantsByTrip[tripId]?.remove(at: index)
            return
        }

        throw RepositoryError.notFound
    }
}
