import Foundation
import SwiftData
import Testing
@testable import TripSplit

@MainActor
@Suite("LocalSettlementRepository")
struct LocalSettlementRepositoryTests {
    // MARK: - SUT Factory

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

    // MARK: - Fetch Settlements

    @Test("Fetch Settlements When Empty Returns Empty Array")
    func fetchSettlements_whenEmpty_returnsEmptyArray() async throws {
        let env = try makeSUT()

        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)
        #expect(settlements.isEmpty)
    }

    // MARK: - Save Settlement

    @Test("Save Settlement Inserts Settlement")
    func saveSettlement_insertsSettlement() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)

        try await env.sut.saveSettlement(TestData.settlement)
        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)

        #expect(settlements.count == 1)
        #expect(settlements.first?.id == TestData.settlement.id)
        #expect(settlements.first?.fromParticipantId == TestData.participant.id)
        #expect(settlements.first?.toParticipantId == TestData.anotherParticipant.id)
    }

    @Test("Save Settlement Updates Existing Settlement")
    func saveSettlement_updatesExistingSettlement() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveSettlement(TestData.settlement)

        var updated = TestData.settlement
        updated.amountCents = 8000
        updated.note = "Updated reimbursement"
        try await env.sut.saveSettlement(updated)

        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)
        #expect(settlements.count == 1)
        #expect(settlements.first?.amountCents == 8000)
        #expect(settlements.first?.note == "Updated reimbursement")
    }

    @Test("Save Settlement When Trip Or Participants Are Missing Throws Not Found")
    func saveSettlement_whenTripOrParticipantsAreMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.saveSettlement(TestData.settlement)
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }

    // MARK: - Delete Settlement

    @Test("Delete Settlement Removes Settlement")
    func deleteSettlement_removesSettlement() async throws {
        let env = try makeSUT()
        try insertTripAndParticipants(in: env.context)
        try await env.sut.saveSettlement(TestData.settlement)

        try await env.sut.deleteSettlement(id: TestData.settlement.id)

        let settlements = try await env.sut.fetchSettlements(tripId: TestData.trip.id)
        #expect(settlements.isEmpty)
    }

    @Test("Delete Settlement When Missing Throws Not Found")
    func deleteSettlement_whenMissing_throwsNotFound() async throws {
        let env = try makeSUT()

        let error = await #expect(throws: RepositoryError.self) {
            try await env.sut.deleteSettlement(id: UUID())
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }
}
