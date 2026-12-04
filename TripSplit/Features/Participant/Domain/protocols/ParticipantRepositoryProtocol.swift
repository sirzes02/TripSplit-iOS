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
    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int]
    func addParticipant(_ participant: Participant, to tripId: UUID) async throws
    func updateParticipant(_ participant: Participant) async throws
    func deleteParticipant(id: UUID) async throws
}
