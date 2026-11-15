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
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        do {
            participants = try await repository.fetchParticipants(tripId: tripID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func addParticipant(name: String,email: String?,to tripID: UUID) async {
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
    
    func updateParticipant(_ participant: Participant,for tripID: UUID) async {
        do {
            try await repository.updateParticipant(participant)
            await loadParticipants(for: tripID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func deleteParticipant(id: UUID,from tripID: UUID) async {
        do {
            try await repository.deleteParticipant(id: id)
            await loadParticipants(for: tripID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
