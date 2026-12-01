//
//  LocalSettlementRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class LocalSettlementRepositoryTests: XCTestCase {
    private struct TestEnvironment {
        let sut: LocalSettlementRepository
        let context: ModelContext
    }

    private func makeSUT() throws -> TestEnvironment {
        let schema = Schema([TripEntity.self, ParticipantEntity.self, SettlementEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        return TestEnvironment(sut: LocalSettlementRepository(context: context), context: context)
    }

    private func insertTripAndParticipants(in context: ModelContext) throws {
        let trip = TripMapper.toEntity(TestData.trip)
        let first = ParticipantMapper.toEntity(TestData.participant, trip: trip)
        let second = ParticipantMapper.toEntity(TestData.anotherParticipant, trip: trip)
        trip.participants = [first, second]
        context.insert(trip)
        try context.save()
    }

    func testFetchSettlements_whenEmpty_returnsEmptyArray() async throws {
        let env = try makeSUT()

        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)
        XCTAssertTrue(settlements.isEmpty)
    }

    func testSaveSettlement_insertsSettlement() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        try await env.sut.saveSettlement(TestData.settlement)
        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)

        XCTAssertEqual(settlements.count, 1)
        XCTAssertEqual(settlements.first?.id, TestData.settlement.id)
        XCTAssertEqual(settlements.first?.fromParticipantId, TestData.participant.id)
        XCTAssertEqual(settlements.first?.toParticipantId, TestData.anotherParticipant.id)
    }

    func testSaveSettlement_updatesExistingSettlement() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveSettlement(TestData.settlement)

        var updated = TestData.settlement
        updated.amountCents = 8000
        updated.note = "Updated reimbursement"
        try await env.sut.saveSettlement(updated)

        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)
        XCTAssertEqual(settlements.count, 1)
        XCTAssertEqual(settlements.first?.amountCents, 8000)
        XCTAssertEqual(settlements.first?.note, "Updated reimbursement")
    }

    func testSaveSettlement_whenTripOrParticipantsAreMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        do {
            try await env.sut.saveSettlement(TestData.settlement)
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error.
        }
    }

    func testDeleteSettlement_removesSettlement() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveSettlement(TestData.settlement)

        try await env.sut.deleteSettlement(id: TestData.settlement.id)

        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)
        XCTAssertTrue(settlements.isEmpty)
    }

    func testDeleteSettlement_whenMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        do {
            try await env.sut.deleteSettlement(id: UUID())
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error.
        }
    }
}
