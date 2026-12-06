import Foundation
import OSLog
import SwiftData
import SwiftUI

final class AppDependencies {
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
        tripUseCase = DefaultTripUseCase(
            tripRepository: tripRepository,
            participantRepository: participantRepository
        )
        participantUseCase = DefaultParticipantUseCase(repository: participantRepository)
        expenseUseCase = DefaultExpenseUseCase(repository: expenseRepository)
        balanceUseCase = DefaultBalanceUseCase(
            expenseRepository: expenseRepository,
            settlementRepository: settlementRepository
        )
        settlementUseCase = DefaultSettlementUseCase(repository: settlementRepository)
    }
}

extension EnvironmentValues {
    @Entry var appDependencies: AppDependencies?
}

final class DependencyContainer {
    let modelContainer: ModelContainer
    let appDependencies: AppDependencies

    init(environment: AppEnvironment = .production) throws {
        let schema = Schema(versionedSchema: TripSplitSchemaV1.self)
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
            "Initialized SwiftData container for environment: \(String(describing: environment))"
        )

        modelContainer = container

        let context = container.mainContext
        let expenseRepository = LocalExpenseRepository(context: context)
        appDependencies = AppDependencies(
            tripRepository: LocalTripRepository(context: context),
            participantRepository: LocalParticipantRepository(context: context),
            expenseRepository: expenseRepository,
            settlementRepository: LocalSettlementRepository(context: context)
        )

        // Receipt files left behind by an interrupted save or delete are removed once per launch.
        // An in-memory store has no attachments, so cleaning would delete every receipt on disk.
        if !environment.usesInMemoryStore {
            do {
                try expenseRepository.cleanupOrphanedReceiptFiles()
            } catch {
                AppLogger.persistence.error("Failed to clean up orphaned receipt files")
            }
        }
    }
}
