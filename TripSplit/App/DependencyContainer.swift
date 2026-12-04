//
//  DependencyContainer.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import OSLog
import SwiftData
import SwiftUI

@MainActor
final class AppDependencies {
    let tripRepository: any TripRepositoryProtocol
    let participantRepository: any ParticipantRepositoryProtocol
    let expenseRepository: any ExpenseRepositoryProtocol
    let settlementRepository: any SettlementRepositoryProtocol
    let tripUseCase: any TripUseCaseProtocol
    let participantUseCase: any ParticipantUseCaseProtocol
    let expenseUseCase: any ExpenseUseCaseProtocol
    let balanceUseCase: any BalanceUseCaseProtocol
    let settlementUseCase: any SettlementUseCaseProtocol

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
        tripUseCase = DefaultTripUseCase(
            tripRepository: tripRepository,
            participantRepository: participantRepository
        )
        participantUseCase = DefaultParticipantUseCase(repository: participantRepository)
        expenseUseCase = DefaultExpenseUseCase(repository: expenseRepository)
        balanceUseCase = DefaultBalanceUseCase(
            expenseRepository: expenseRepository,
            settlementRepository: settlementRepository,
            participantRepository: participantRepository
        )
        settlementUseCase = DefaultSettlementUseCase(repository: settlementRepository)
    }
}

extension EnvironmentValues {
    @Entry var appDependencies: AppDependencies?
}

@MainActor
final class DependencyContainer {
    let modelContainer: ModelContainer
    let appDependencies: AppDependencies

    init(environment: AppEnvironment = .production) throws {
        let schema = Schema(TripSplitSchemaV1.models)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: environment.usesInMemoryStore
        )
        let container = try ModelContainer(
            for: schema,
            migrationPlan: TripSplitMigrationPlan.self,
            configurations: [configuration]
        )
        AppLogger.persistence.info(
            "Initialized SwiftData container for environment: \\(String(describing: environment))"
        )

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
