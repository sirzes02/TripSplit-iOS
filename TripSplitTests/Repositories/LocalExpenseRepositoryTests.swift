//
//  LocalExpenseRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import UIKit
import XCTest

@MainActor
final class LocalExpenseRepositoryTests: XCTestCase {
    private struct TestEnvironment {
        let sut: LocalExpenseRepository
        let context: ModelContext
        let receiptStore: MemoryReceiptFileStore
    }

    private final class MemoryReceiptFileStore: ReceiptFileStore {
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
            ExpenseAttachmentEntity.self,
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

    func testFetchExpenses_whenEmpty_returnsEmptyArray() async throws {
        let env = try makeSUT()

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertTrue(expenses.isEmpty)
    }

    func testSaveExpense_insertsExpenseWithShares() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        try await env.sut.saveExpense(TestData.expense)
        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)

        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.id, TestData.expense.id)
        XCTAssertEqual(expenses.first?.shares.count, 2)
    }

    func testSaveExpense_updatesExistingExpenseAndReplacesShares() async throws {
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
        XCTAssertEqual(expenses.count, 1)
        XCTAssertEqual(expenses.first?.description, "Updated dinner")
        XCTAssertEqual(expenses.first?.amountCents, 15000)
        XCTAssertEqual(expenses.first?.shares.count, 1)
    }

    func testSaveExpense_withReceipt_savesFileAndAttachmentReference() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let attachmentId = UUID()
        var expense = TestData.expense
        expense.receiptAttachmentId = attachmentId
        let receiptData = makeReceiptData()

        try await env.sut.saveExpense(expense, receiptData: receiptData)

        let fetched = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertEqual(fetched.first?.receiptAttachmentId, attachmentId)
        let savedData = try env.sut.fetchReceiptData(attachmentId: attachmentId)
        XCTAssertNotNil(UIImage(data: savedData))
        XCTAssertLessThanOrEqual(savedData.count, ReceiptImageProcessor.maxStoredBytes)
    }

    func testSaveExpense_whenReceiptDataIsNotAnImage_throwsInvalidData() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        do {
            try await env.sut.saveExpense(expense, receiptData: Data([0x01, 0x02]))
            XCTFail("Expected RepositoryError.invalidData")
        } catch RepositoryError.invalidData {
            // Expected error.
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertTrue(expenses.isEmpty)
        XCTAssertTrue(env.receiptStore.files.isEmpty)
    }

    func testSaveExpense_whenReceiptFileSaveFails_doesNotPersistExpense() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        env.receiptStore.saveError = RepositoryError.operationFailed

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        do {
            try await env.sut.saveExpense(expense, receiptData: makeReceiptData())
            XCTFail("Expected RepositoryError.operationFailed")
        } catch RepositoryError.operationFailed {
            // Expected error.
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertTrue(expenses.isEmpty)
        XCTAssertTrue(env.receiptStore.files.isEmpty)
    }

    func testSaveExpense_whenSwiftDataSaveFails_removesNewReceiptFile() async throws {
        let env = try makeSUT(saveContext: {
            throw RepositoryError.operationFailed
        })
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        do {
            try await env.sut.saveExpense(expense, receiptData: makeReceiptData())
            XCTFail("Expected SwiftData save to fail")
        } catch RepositoryError.operationFailed {
            // Expected error.
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertTrue(expenses.isEmpty)
        XCTAssertTrue(env.receiptStore.files.isEmpty)
    }

    func testCleanupOrphanedReceiptFiles_removesFilesWithoutAttachmentEntity() throws {
        let env = try makeSUT()
        let orphanId = UUID()
        env.receiptStore.addOrphan(data: makeReceiptData(), id: orphanId)

        try env.sut.cleanupOrphanedReceiptFiles()

        XCTAssertNil(env.receiptStore.files[orphanId])
    }

    func testSaveExpense_withNewAttachmentAndNoData_throwsInvalidData() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        var expense = TestData.expense
        expense.receiptAttachmentId = UUID()

        do {
            try await env.sut.saveExpense(expense)
            XCTFail("Expected RepositoryError.invalidData")
        } catch RepositoryError.invalidData {
            // Expected error.
        }

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertTrue(expenses.isEmpty)
    }

    func testSaveExpense_replacingReceiptDeletesOldFileAndStoresNewFile() async throws {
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

        XCTAssertNil(env.receiptStore.files[oldAttachmentId])
        XCTAssertNotNil(env.receiptStore.files[newAttachmentId])
        XCTAssertNotEqual(env.receiptStore.files[newAttachmentId], oldData)
        let fetched = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertEqual(fetched.first?.receiptAttachmentId, newAttachmentId)
        let attachments = try env.context.fetch(FetchDescriptor<ExpenseAttachmentEntity>())
        XCTAssertEqual(attachments.map(\.id), [newAttachmentId])
    }

    func testSaveExpense_removingReceiptDeletesOldFile() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let attachmentId = UUID()
        let receiptData = makeReceiptData()
        var expense = TestData.expense
        expense.receiptAttachmentId = attachmentId
        try await env.sut.saveExpense(expense, receiptData: receiptData)

        expense.receiptAttachmentId = nil
        try await env.sut.saveExpense(expense)

        XCTAssertNil(env.receiptStore.files[attachmentId])
        let fetched = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertNil(fetched.first?.receiptAttachmentId)
        let attachments = try env.context.fetch(FetchDescriptor<ExpenseAttachmentEntity>())
        XCTAssertTrue(attachments.isEmpty)
    }

    func testSaveExpense_whenTripOrPayerIsMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        do {
            try await env.sut.saveExpense(TestData.expense)
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error.
        }
    }

    func testDeleteExpense_removesExpense() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveExpense(TestData.expense)

        try await env.sut.deleteExpense(id: TestData.expense.id)

        let expenses = try await env.sut.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertTrue(expenses.isEmpty)
    }

    func testDeleteExpense_deletesReceiptFile() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        let attachmentId = UUID()
        var expense = TestData.expense
        expense.receiptAttachmentId = attachmentId
        try await env.sut.saveExpense(expense, receiptData: makeReceiptData())

        try await env.sut.deleteExpense(id: expense.id)

        XCTAssertNil(env.receiptStore.files[attachmentId])
    }

    func testDeleteExpense_whenMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        do {
            try await env.sut.deleteExpense(id: UUID())
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error.
        }
    }
}
