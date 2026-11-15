//
//  ParticipantRepositoryProtocol.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

@MainActor
protocol ParticipantRepositoryProtocol {
    func fetchParticipants(tripId: UUID) async throws -> [Participant]
    func addParticipant(_ participant: Participant, to tripId: UUID) async throws
    func updateParticipant(_ participant: Participant) async throws
    func deleteParticipant(id: UUID) async throws
}
