import Foundation
import SwiftData
import Testing
@testable import TripSplit
import UIKit

@MainActor
@Suite("LocalExpenseRepository")
struct LocalExpenseRepositoryTests {
    // MARK: - SUT Factory

    private struct TestEnvironment {
        let sut: LocalExpenseRepository
        let context: ModelContext
        let receiptStore: MemoryReceiptFileStore
    }

    private final class MemoryReceiptFileStore: ReceiptFileStoreProtocol {
        private(set) var files: [UUID: Data] = [:]
        var saveError: Error?

        func save(_ data: Data, id: UUID) throws {
            if let saveError {
                throw saveError
            }
            files[id] = data
        }

        func load(id: UUID) throws -> Data {
            guard let data = files[id] else {
                throw RepositoryError.notFound
            }
            return data
        }

        func delete(id: UUID) throws {
            files[id] = nil
        }

        func removeOrphanedFiles(excluding ids: Set<UUID>) throws {
            files = files.filter { ids.contains($0.key) }
        }

        func addOrphan(data: Data, id: UUID) {
            files[id] = data
        }
    }

    private func makeSUT(saveContext: (() throws -> Void)? = nil) throws -> TestEnvironment {
        let schema = Schema([
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
            ExpenseAttachmentEntity.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        let receiptStore = MemoryReceiptFileStore()
        return TestEnvironment(
            sut: LocalExpenseRepository(
                context: context,
                receiptFileStore: receiptStore,
                saveContext: saveContext
            ),
            context: context,
            receiptStore: receiptStore
        )
    }

    private func makeReceiptData() -> Data {
        UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).jpegData(
            withCompressionQuality: 0.9
        ) { rendererContext in
            UIColor.systemBlue.setFill()
            rendererContext.fill(CGRect(x: 0, y: 0, width: 40, height: 40))
        }
    }

    private func insertTripAndParticipants(in context: ModelContext) throws {
        let trip = TripMapper.toEntity(TestData.trip)
        let first = ParticipantMapper.toEntity(TestData.participant, trip: trip)
        let second = ParticipantMapper.toEntity(TestData.anotherParticipant, trip: trip)
        trip.participants = [first, second]
        context.insert(trip)
        try context.save()
    }

    // MARK: - Fetch Expenses

    @Test("Fetch Expenses When Empty Returns Empty Array")
    func fetchExpenses_whenEmpty_returnsEmptyArray() async throws {
        let env = try makeSUT()

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
    }

    // MARK: - Save Expense

    @Test("Save Expense Inserts Expense With Shares")
    func saveExpense_insertsExpenseWithShares() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        try await env.sut.saveExpense(TestData.expense)
        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)

        #expect(expenses.count == 1)
        #expect(expenses.first?.id == TestData.expense.id)
        #expect(expenses.first?.shares.count == 2)
    }

    @Test("Save Expense Updates Existing Expense And Replaces Shares")
    func saveExpense_updatesExistingExpenseAndReplacesShares() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveExpense(TestData.expense)

        var updated = TestData.expense
        updated.description = "Updated dinner"
        updated.amountCents = 15000
        updated.shares = [ExpenseShare(
            id: UUID(),
            expenseId: updated.id,
            participantId: TestData.participant.id,
            shareBasisPoints: 10000,
            amountOwedCents: 15000
        )]
        try await env.sut.saveExpense(updated)

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.count == 1)
        #expect(expenses.first?.description == "Updated dinner")
        #expect(expenses.first?.amountCents == 15000)
        #expect(expenses.first?.shares.count == 1)
    }

    @Test("Save Expense With Receipt Saves File And Attachment Reference")
    func saveExpense_withReceipt_savesFileAndAttachmentReference() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let attachmentId = UUID()
        var expense = TestData.expense
        expense.receiptAttachmentId = attachmentId
        let receiptData = makeReceiptData()

        try await env.sut.saveExpense(expense, receiptData: receiptData)

        let fetched = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(fetched.first?.receiptAttachmentId == attachmentId)
        let savedData = try env.sut.fetchReceiptData(attachmentId: attachmentId)
        #expect(UIImage(data: savedData) != nil)
        #expect(savedData.count <= ReceiptImageProcessor.maxStoredBytes)
    }

    @Test("Save Expense When Receipt Data Is Not An Image Throws Invalid Receipt Image")
    func saveExpense_whenReceiptDataIsNotAnImage_throwsInvalidReceiptImage() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveExpense(expense, receiptData: Data([0x01, 0x02]))
        }
        guard case .invalidReceiptImage = error else {
            Issue.record("Expected RepositoryError.invalidReceiptImage, got \(String(describing: error))")
            return
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
        #expect(env.receiptStore.files.isEmpty)
    }

    @Test("Save Expense When Receipt File Save Fails Does Not Persist Expense")
    func saveExpense_whenReceiptFileSaveFails_doesNotPersistExpense() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        env.receiptStore.saveError = RepositoryError.operationFailed

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveExpense(expense, receiptData: makeReceiptData())
        }
        guard case .operationFailed = error else {
            Issue.record("Expected RepositoryError.operationFailed, got \(String(describing: error))")
            return
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
        #expect(env.receiptStore.files.isEmpty)
    }

    @Test("Save Expense When Swift Data Save Fails Removes New Receipt File")
    func saveExpense_whenSwiftDataSaveFails_removesNewReceiptFile() async throws {
        let env = try makeSUT(saveContext: {
            throw RepositoryError.operationFailed
        })
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveExpense(expense, receiptData: makeReceiptData())
        }
        guard case .operationFailed = error else {
            Issue.record("Expected RepositoryError.operationFailed, got \(String(describing: error))")
            return
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
        #expect(env.receiptStore.files.isEmpty)
    }

    @Test("Save Expense With New Attachment And No Data Throws Invalid Data")
    func saveExpense_withNewAttachmentAndNoData_throwsInvalidData() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveExpense(expense)
        }
        guard case .invalidData = error else {
            Issue.record("Expected RepositoryError.invalidData, got \(String(describing: error))")
            return
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
    }

    @Test("Save Expense Without Shares Throws Invalid Data")
    func saveExpense_withoutShares_throwsInvalidData() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.shares = []

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveExpense(expense)
        }
        guard case .invalidData = error else {
            Issue.record("Expected RepositoryError.invalidData, got \(String(describing: error))")
            return
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
    }

    @Test("Save Expense Replacing Receipt Deletes Old File And Stores New File")
    func saveExpense_replacingReceiptDeletesOldFileAndStoresNewFile() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let oldAttachmentId = UUID()
        let newAttachmentId = UUID()
        let oldData = makeReceiptData()
        let newData = makeReceiptData()
        var expense = TestData.expense
        expense.receiptAttachmentId = oldAttachmentId
        try await env.sut.saveExpense(expense, receiptData: oldData)

        expense.receiptAttachmentId = newAttachmentId
        try await env.sut.saveExpense(expense, receiptData: newData)

        #expect(env.receiptStore.files[oldAttachmentId] == nil)
        #expect(env.receiptStore.files[newAttachmentId] != nil)
        #expect(env.receiptStore.files[newAttachmentId] != oldData)
        let fetched = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(fetched.first?.receiptAttachmentId == newAttachmentId)
        let attachments = try env.context.fetch(FetchDescriptor<ExpenseAttachmentEntity>())
        #expect(attachments.map(\.id) == [newAttachmentId])
    }

    @Test("Save Expense Removing Receipt Deletes Old File")
    func saveExpense_removingReceiptDeletesOldFile() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let attachmentId = UUID()
        let receiptData = makeReceiptData()
        var expense = TestData.expense
        expense.receiptAttachmentId = attachmentId
        try await env.sut.saveExpense(expense, receiptData: receiptData)

        expense.receiptAttachmentId = nil
        try await env.sut.saveExpense(expense)

        #expect(env.receiptStore.files[attachmentId] == nil)
        let fetched = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(fetched.first?.receiptAttachmentId == nil)
        let attachments = try env.context.fetch(FetchDescriptor<ExpenseAttachmentEntity>())
        #expect(attachments.isEmpty)
    }

    @Test("Save Expense When Trip Or Payer Is Missing Throws Not Found")
    func saveExpense_whenTripOrPayerIsMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveExpense(TestData.expense)
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }

    // MARK: - Cleanup Orphaned Receipt Files

    @Test("Cleanup Orphaned Receipt Files Removes Files Without Attachment Entity")
    func cleanupOrphanedReceiptFiles_removesFilesWithoutAttachmentEntity() throws {
        let env = try makeSUT()
        let orphanId = UUID()
        env.receiptStore.addOrphan(data: makeReceiptData(), id: orphanId)

        try env.sut.cleanupOrphanedReceiptFiles()

        #expect(env.receiptStore.files[orphanId] == nil)
    }

    // MARK: - Delete Expense

    @Test("Delete Expense Removes Expense")
    func deleteExpense_removesExpense() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveExpense(TestData.expense)

        try await env.sut.deleteExpense(id: TestData.expense.id)

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses.isEmpty)
    }

    @Test("Delete Expense Deletes Receipt File")
    func deleteExpense_deletesReceiptFile() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let attachmentId = UUID()
        var expense = TestData.expense
        expense.receiptAttachmentId = attachmentId
        try await env.sut.saveExpense(expense, receiptData: makeReceiptData())

        try await env.sut.deleteExpense(id: expense.id)

        #expect(env.receiptStore.files[attachmentId] == nil)
    }

    @Test("Delete Expense When Missing Throws Not Found")
    func deleteExpense_whenMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.deleteExpense(id: UUID())
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }
}
