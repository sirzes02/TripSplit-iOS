import SwiftData

enum TripSplitSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
            ExpenseAttachmentEntity.self,
            SettlementEntity.self,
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
