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
        let schema = Schema([
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
            ExpenseAttachmentEntity.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        let container = try ModelContainer(for: schema, configurations: [configuration])

        modelContainer = container

        let context = container.mainContext

        tripRepository = LocalTripRepository(context: context)
        participantRepository = LocalParticipantRepository(context: context)
    }
}
