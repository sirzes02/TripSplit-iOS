//
//  DependencyContainer.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData

@MainActor
final class DependencyContainer {
    let modelContainer: ModelContainer
    let tripRepository: any TripRepositoryProtocol
    let participantRepository: any ParticipantRepositoryProtocol
    
    init() throws {
        let schema = Schema([TripEntity.self, ParticipantEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        
        self.modelContainer = container
        
        let context = container.mainContext
        
        self.tripRepository = LocalTripRepository(context: context)
        self.participantRepository = LocalParticipantRepository(context: context)
    }
}
