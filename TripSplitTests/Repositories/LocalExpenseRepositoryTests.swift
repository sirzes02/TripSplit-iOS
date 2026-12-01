//
//  LocalExpenseRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class LocalExpenseRepositoryTests: XCTestCase {
    private struct TestEnvironment {
        let sut: LocalExpenseRepository
        let context: ModelContext
    }

    private func makeSUT() throws -> TestEnvironment {
        let schema = Schema([
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        return TestEnvironment(sut: LocalExpenseRepository(context: context), context: context)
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
