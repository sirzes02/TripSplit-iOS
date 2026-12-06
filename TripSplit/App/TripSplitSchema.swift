import SwiftData

/// Frozen snapshot of the first store layout. Never edit these models: add a
/// `TripSplitSchemaV2`, point the entity typealiases to it and add a migration stage.
enum TripSplitSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
            ExpenseAttachmentEntity.self,
            SettlementEntity.self
        ]
    }
}

enum TripSplitMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [TripSplitSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
