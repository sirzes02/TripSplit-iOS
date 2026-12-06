import Foundation
import SwiftData

final class LocalExpenseRepository: ExpenseRepositoryProtocol {
    // MARK: - Dependencies

    private let context: ModelContext
    private let receiptFileStore: any ReceiptFileStoreProtocol
    private let saveContext: () throws -> Void

    // MARK: - Init

    init(
        context: ModelContext,
        receiptFileStore: (any ReceiptFileStoreProtocol)? = nil,
        saveContext: (() throws -> Void)? = nil
    ) {
        self.context = context
        self.receiptFileStore = receiptFileStore ?? LocalReceiptFileStore()
        self.saveContext = saveContext ?? { try context.save() }
    }

    // MARK: - ExpenseRepositoryProtocol

    func fetchExpenses(tripId: UUID) async throws -> [Expense] {
        let descriptor = FetchDescriptor<ExpenseEntity>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )

        return try context.fetch(descriptor).compactMap(ExpenseMapper.toDomain)
    }

    func saveExpense(_ expense: Expense, receiptData: Data? = nil) async throws {
        guard !expense.shares.isEmpty else {
            throw RepositoryError.invalidData
        }

        let trip = try fetchTrip(id: expense.tripId)
        guard let payer = participant(id: expense.paidByParticipantId, in: trip) else {
            throw RepositoryError.notFound
        }
        let existing = try fetchEntity(id: expense.id)
        let currentAttachmentId = existing?.receiptAttachment?.id

        try validateReceipt(of: expense, currentAttachmentId: currentAttachmentId, receiptData: receiptData)
        let restoreReceipt = try await storeReceipt(
            receiptData,
            for: expense,
            currentAttachmentId: currentAttachmentId
        )

        let entity = upsertEntity(for: expense, existing: existing, trip: trip, payer: payer)
        let replacedAttachmentId = updateAttachment(of: entity, to: expense.receiptAttachmentId)

        do {
            try saveContext()
        } catch {
            context.rollback()
            restoreReceipt()
            throw error
        }

        if let replacedAttachmentId {
            try receiptFileStore.delete(id: replacedAttachmentId)
        }
    }

    func deleteExpense(id: UUID) async throws {
        guard let expense = try fetchEntity(id: id) else {
            throw RepositoryError.notFound
        }

        let attachmentId = expense.receiptAttachment?.id
        context.delete(expense)
        try saveContext()

        if let attachmentId {
            try receiptFileStore.delete(id: attachmentId)
        }
    }

    func fetchReceiptData(attachmentId: UUID) throws -> Data {
        try receiptFileStore.load(id: attachmentId)
    }

    // MARK: - Receipt Files

    func cleanupOrphanedReceiptFiles() throws {
        let attachments = try context.fetch(FetchDescriptor<ExpenseAttachmentEntity>())
        let attachmentIds = Set(attachments.map(\.id))
        try receiptFileStore.removeOrphanedFiles(excluding: attachmentIds)
    }

    // MARK: - Private Methods

    private func fetchTrip(id: UUID) throws -> TripEntity {
        var descriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1

        guard let trip = try context.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        return trip
    }

    private func participant(id: UUID, in trip: TripEntity) -> ParticipantEntity? {
        trip.participants.first { $0.id == id }
    }

    /// A new or replaced attachment needs image data, and image data needs an attachment id.
    private func validateReceipt(
        of expense: Expense,
        currentAttachmentId: UUID?,
        receiptData: Data?
    ) throws {
        let attachmentId = expense.receiptAttachmentId
        let needsNewFile = attachmentId != nil && attachmentId != currentAttachmentId

        if needsNewFile, receiptData == nil {
            throw RepositoryError.invalidData
        }
        if attachmentId == nil, receiptData != nil {
            throw RepositoryError.invalidData
        }
    }

    /// Writes the processed receipt and returns a closure that restores the previous file
    /// if the SwiftData save fails afterwards.
    private func storeReceipt(
        _ receiptData: Data?,
        for expense: Expense,
        currentAttachmentId: UUID?
    ) async throws -> () -> Void {
        guard let receiptData, let attachmentId = expense.receiptAttachmentId else {
            return {}
        }

        let processedData = try await ReceiptImageProcessor.process(receiptData)
        let previousData: Data? = if currentAttachmentId == attachmentId {
            try? receiptFileStore.load(id: attachmentId)
        } else {
            nil
        }
        try receiptFileStore.save(processedData, id: attachmentId)

        return { [receiptFileStore] in
            if let previousData {
                try? receiptFileStore.save(previousData, id: attachmentId)
            } else {
                try? receiptFileStore.delete(id: attachmentId)
            }
        }
    }

    private func upsertEntity(
        for expense: Expense,
        existing: ExpenseEntity?,
        trip: TripEntity,
        payer: ParticipantEntity
    ) -> ExpenseEntity {
        guard let existing else {
            let entity = ExpenseMapper.toEntity(expense, trip: trip, paidBy: payer)
            context.insert(entity)
            return entity
        }

        existing.descriptionText = expense.description
        existing.amountCents = expense.amountCents
        existing.currencyCode = expense.currencyCode
        existing.occurredAt = expense.occurredAt
        existing.paidBy = payer

        existing.shares.forEach(context.delete)
        existing.shares = expense.shares.map { share in
            ExpenseShareMapper.toEntity(
                share,
                expense: existing,
                participant: participant(id: share.participantId, in: trip)
            )
        }

        return existing
    }

    /// Points the entity at the new attachment and returns the id of the one it replaced or
    /// removed, so its file can be deleted once the save succeeds.
    private func updateAttachment(of entity: ExpenseEntity, to attachmentId: UUID?) -> UUID? {
        let oldAttachment = entity.receiptAttachment
        guard oldAttachment?.id != attachmentId else {
            return nil
        }

        entity.receiptAttachment = attachmentId.map {
            ExpenseAttachmentEntity(id: $0, mimeType: "image/jpeg", expense: entity)
        }
        if let oldAttachment {
            context.delete(oldAttachment)
        }

        return oldAttachment?.id
    }

    private func fetchEntity(id: UUID) throws -> ExpenseEntity? {
        var descriptor = FetchDescriptor<ExpenseEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1

        return try context.fetch(descriptor).first
    }
}
