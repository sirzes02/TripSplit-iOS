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

    // swiftlint:disable:next function_body_length cyclomatic_complexity
    func saveExpense(_ expense: Expense, receiptData: Data? = nil) async throws {
        let tripId = expense.tripId
        var tripDescriptor = FetchDescriptor<TripEntity>(
            predicate: #Predicate { $0.id == tripId }
        )
        tripDescriptor.fetchLimit = 1

        guard
            let trip = try context.fetch(tripDescriptor).first,
            let payer = trip.participants.first(where: { $0.id == expense.paidByParticipantId })
        else {
            throw RepositoryError.notFound
        }
        let existing = try fetchEntity(id: expense.id)

        let currentAttachmentId = existing?.receiptAttachment?.id
        let hasNewOrReplacedAttachment = expense.receiptAttachmentId != nil
            && currentAttachmentId != expense.receiptAttachmentId

        if hasNewOrReplacedAttachment, receiptData == nil {
            throw RepositoryError.invalidData
        }
        if expense.receiptAttachmentId == nil, receiptData != nil {
            throw RepositoryError.invalidData
        }

        let normalizedReceiptData: Data? = if let receiptData {
            try ReceiptImageProcessor.process(receiptData)
        } else {
            nil
        }

        let previousReceiptData: Data? = if let currentAttachmentId,
                                            currentAttachmentId == expense.receiptAttachmentId,
                                            receiptData != nil
        {
            try? receiptFileStore.load(id: currentAttachmentId)
        } else {
            nil
        }

        if let normalizedReceiptData, let attachmentId = expense.receiptAttachmentId {
            try receiptFileStore.save(normalizedReceiptData, id: attachmentId)
        }

        let savedExpense: ExpenseEntity

        if let existing {
            savedExpense = existing
            savedExpense.descriptionText = expense.description
            savedExpense.amountCents = expense.amountCents
            savedExpense.currencyCode = expense.currencyCode
            savedExpense.occurredAt = expense.occurredAt
            savedExpense.paidBy = payer
        } else {
            savedExpense = ExpenseMapper.toEntity(
                expense,
                trip: trip,
                paidBy: payer
            )
            context.insert(savedExpense)
        }

        savedExpense.shares.forEach(context.delete)
        savedExpense.shares = expense.shares.map { share in
            ExpenseShareMapper.toEntity(
                share,
                expense: savedExpense,
                participant: trip.participants.first { $0.id == share.participantId }
            )
        }

        let oldAttachment = savedExpense.receiptAttachment

        if let attachmentId = expense.receiptAttachmentId {
            if oldAttachment?.id != attachmentId {
                savedExpense.receiptAttachment = ExpenseAttachmentEntity(
                    id: attachmentId,
                    mimeType: "image/jpeg",
                    expense: savedExpense
                )
            }
        } else {
            savedExpense.receiptAttachment = nil
        }

        if let oldAttachment, oldAttachment.id != expense.receiptAttachmentId {
            context.delete(oldAttachment)
        }

        do {
            try saveContext()
        } catch {
            context.rollback()

            if let attachmentId = expense.receiptAttachmentId, receiptData != nil {
                if let previousReceiptData {
                    try? receiptFileStore.save(previousReceiptData, id: attachmentId)
                } else {
                    try? receiptFileStore.delete(id: attachmentId)
                }
            }

            throw error
        }

        if let oldAttachment, oldAttachment.id != expense.receiptAttachmentId {
            try receiptFileStore.delete(id: oldAttachment.id)
        }
        try? cleanupOrphanedReceiptFiles()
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
        try? cleanupOrphanedReceiptFiles()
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

    private func fetchEntity(id: UUID) throws -> ExpenseEntity? {
        var descriptor = FetchDescriptor<ExpenseEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1

        return try context.fetch(descriptor).first
    }
}
