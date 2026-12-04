//
//  DependencyContainer.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData
import SwiftUI

@MainActor
final class AppDependencies {
    let tripRepository: any TripRepositoryProtocol
    let participantRepository: any ParticipantRepositoryProtocol
    let expenseRepository: any ExpenseRepositoryProtocol
    let settlementRepository: any SettlementRepositoryProtocol

    init(
        tripRepository: any TripRepositoryProtocol,
        participantRepository: any ParticipantRepositoryProtocol,
        expenseRepository: any ExpenseRepositoryProtocol,
        settlementRepository: any SettlementRepositoryProtocol
    ) {
        self.tripRepository = tripRepository
        self.participantRepository = participantRepository
        self.expenseRepository = expenseRepository
        self.settlementRepository = settlementRepository
    }
}

extension EnvironmentValues {
    @Entry var appDependencies: AppDependencies?
}

@MainActor
final class DependencyContainer {
    let modelContainer: ModelContainer
    let appDependencies: AppDependencies

    init(isStoredInMemoryOnly: Bool = false) throws {
        let schema = Schema([
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
            ExpenseAttachmentEntity.self,
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: isStoredInMemoryOnly
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])

        modelContainer = container

        let context = container.mainContext
        appDependencies = AppDependencies(
            tripRepository: LocalTripRepository(context: context),
            participantRepository: LocalParticipantRepository(context: context),
            expenseRepository: LocalExpenseRepository(context: context),
            settlementRepository: LocalSettlementRepository(context: context)
        )
    }
}
