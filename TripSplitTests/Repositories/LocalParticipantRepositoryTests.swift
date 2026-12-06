//
//  LocalParticipantRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import TripSplit

@MainActor
@Suite("LocalParticipantRepository")
// swiftlint:disable:next type_body_length
struct LocalParticipantRepositoryTests {
    // MARK: - Helpers

    private struct TestEnvironment {
        let sut: LocalParticipantRepository
        let container: ModelContainer
        let context: ModelContext
    }

    private func makeSUT() throws -> TestEnvironment {
        let schema = Schema([
            TripEntity.self,
            ParticipantEntity.self,
            ExpenseEntity.self,
            ExpenseShareEntity.self,
            ExpenseAttachmentEntity.self,
            SettlementEntity.self,
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )
        let container = try ModelContainer(
            for: schema,
            configurations: [configuration]
        )
        let context = ModelContext(container)
        let repository = LocalParticipantRepository(context: context)

        return TestEnvironment(
            sut: repository,
            container: container,
            context: context
        )
    }

    private func insertTrip(
        _ trip: Trip,
        into context: ModelContext
    ) throws {
        context.insert(TripMapper.toEntity(trip))
        try context.save()
    }

    // MARK: - Fetch Participants

    @Test("Fetch Participants When Database Is Empty")
    func fetchParticipants_whenDatabaseIsEmpty() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context
        try insertTrip(TestData.trip, into: context)

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        #expect(participants.isEmpty)
    }

    @Test("Fetch Participants Returns Only Participants From Requested Trip")
    func fetchParticipants_returnsOnlyParticipantsFromRequestedTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        try insertTrip(TestData.trip, into: context)
        try insertTrip(TestData.anotherTrip, into: context)

        try await sut.addParticipant(
            TestData.participant,
            to: TestData.trip.id
        )

        try await sut.addParticipant(
            TestData.anotherParticipant,
            to: TestData.anotherTrip.id
        )

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        #expect(participants.count == 1)
        #expect(participants.first?.id == TestData.participant.id)
    }

    @Test("Fetch Participants Orders By Creation Date")
    func fetchParticipants_ordersByCreationDate() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        try insertTrip(TestData.trip, into: context)

        let laterParticipant = Participant(
            id: UUID(),
            name: "Laura",
            createdAt: Date(timeIntervalSince1970: 1_800_000_000)
        )

        let earlierParticipant = Participant(
            id: UUID(),
            name: "Santiago",
            createdAt: Date(timeIntervalSince1970: 1_700_000_000)
        )

        try await sut.addParticipant(
            laterParticipant,
            to: TestData.trip.id
        )

        try await sut.addParticipant(
            earlierParticipant,
            to: TestData.trip.id
        )

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        #expect(participants.map(\.id) == [earlierParticipant.id, laterParticipant.id])
    }

    @Test("Fetch Participant Counts Returns Counts For Requested Trips In One Operation")
    func fetchParticipantCounts_returnsCountsForRequestedTripsInOneOperation() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        try insertTrip(TestData.trip, into: context)
        try insertTrip(TestData.anotherTrip, into: context)

        try await sut.addParticipant(
            TestData.participant,
            to: TestData.trip.id
        )
        try await sut.addParticipant(
            TestData.anotherParticipant,
            to: TestData.trip.id
        )

        let counts = try await sut.fetchParticipantCounts(
            for: [TestData.trip.id, TestData.anotherTrip.id]
        )

        #expect(counts[TestData.trip.id] == 2)
        #expect(counts[TestData.anotherTrip.id] == 0)
    }

    // MARK: - Add Participant

    @Test("Add Participant Inserts Participant To Trip")
    func addParticipant_insertsParticipantToTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        try insertTrip(TestData.trip, into: context)

        try await sut.addParticipant(
            TestData.participant,
            to: TestData.trip.id
        )

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        #expect(participants.count == 1)
        #expect(participants.first?.id == TestData.participant.id)
    }

    @Test("Add Participant When Trip Does Not Exist Throws Not Found")
    func addParticipant_whenTripDoesNotExist_throwsNotFound() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        let error = await #expect(throws: RepositoryError.self) {
            try await sut.addParticipant(
                TestData.participant,
                to: UUID()
            )
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }

    // MARK: - Update Participant

    @Test("Update Participant Updates Existing Participant")
    func updateParticipant_updatesExistingParticipant() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        try insertTrip(TestData.trip, into: context)

        try await sut.addParticipant(
            TestData.participant,
            to: TestData.trip.id
        )

        let updatedParticipant = Participant(
            id: TestData.participant.id,
            name: "Santiago Updated",
            email: "updated@example.com",
            createdAt: TestData.participant.createdAt
        )

        try await sut.updateParticipant(updatedParticipant)

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        #expect(participants.count == 1)
        #expect(participants.first?.name == "Santiago Updated")
        #expect(participants.first?.email == "updated@example.com")
    }

    @Test("Update Participant When Participant Does Not Exist Throws Not Found")
    func updateParticipant_whenParticipantDoesNotExist_throwsNotFound() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        let error = await #expect(throws: RepositoryError.self) {
            try await sut.updateParticipant(TestData.participant)
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }

    // MARK: - Delete Participant

    @Test("Delete Participant Removes Existing Participant")
    func deleteParticipant_removesExistingParticipant() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        try insertTrip(TestData.trip, into: context)

        try await sut.addParticipant(
            TestData.participant,
            to: TestData.trip.id
        )

        try await sut.deleteParticipant(
            id: TestData.participant.id
        )

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        #expect(participants.isEmpty)
    }

    @Test("Delete Participant When Used By Expense Throws Participant Has Financial Data")
    func deleteParticipant_whenUsedByExpense_throwsParticipantHasFinancialData() async throws {
        let environment = try makeSUT()
        let context = environment.context
        try insertTrip(TestData.trip, into: context)
        try await environment.sut.addParticipant(TestData.participant, to: TestData.trip.id)
        try await environment.sut.addParticipant(TestData.anotherParticipant, to: TestData.trip.id)

        let trip = try #require(
            context.fetch(FetchDescriptor<TripEntity>()).first
        )
        let payer = try #require(
            trip.participants.first { $0.id == TestData.participant.id }
        )
        let expense = ExpenseEntity(
            descriptionText: "Dinner",
            amountCents: 1000,
            currencyCode: "COP",
            occurredAt: .now,
            createdAt: .now,
            trip: trip,
            paidBy: payer
        )
        context.insert(expense)
        try context.save()

        let error = await #expect(throws: RepositoryError.self) {
            try await environment.sut.deleteParticipant(id: TestData.participant.id)
        }
        guard case .participantHasFinancialData = error else {
            Issue.record("Expected RepositoryError.participantHasFinancialData, got \(String(describing: error))")
            return
        }

        let remainingParticipants = try await environment.sut.fetchParticipants(
            tripId: TestData.trip.id
        )
        #expect(remainingParticipants.count == 2)
    }

    @Test("Delete Participant When Used By Expense Share Throws Participant Has Financial Data")
    func deleteParticipant_whenUsedByExpenseShare_throwsParticipantHasFinancialData() async throws {
        let environment = try makeSUT()
        let context = environment.context
        try insertTrip(TestData.trip, into: context)
        try await environment.sut.addParticipant(TestData.participant, to: TestData.trip.id)
        try await environment.sut.addParticipant(TestData.anotherParticipant, to: TestData.trip.id)

        let trip = try #require(
            context.fetch(FetchDescriptor<TripEntity>()).first
        )
        let payer = try #require(
            trip.participants.first { $0.id == TestData.participant.id }
        )
        let debtor = try #require(
            trip.participants.first { $0.id == TestData.anotherParticipant.id }
        )
        let expense = ExpenseEntity(
            descriptionText: "Dinner",
            amountCents: 1000,
            currencyCode: "COP",
            occurredAt: .now,
            createdAt: .now,
            trip: trip,
            paidBy: payer
        )
        context.insert(expense)
        context.insert(
            ExpenseShareEntity(
                shareBasisPoints: 10000,
                amountOwedCents: 1000,
                expense: expense,
                participant: debtor
            )
        )
        try context.save()

        let error = await #expect(throws: RepositoryError.self) {
            try await environment.sut.deleteParticipant(id: TestData.anotherParticipant.id)
        }
        guard case .participantHasFinancialData = error else {
            Issue.record("Expected RepositoryError.participantHasFinancialData, got \(String(describing: error))")
            return
        }

        let remainingParticipants = try await environment.sut.fetchParticipants(
            tripId: TestData.trip.id
        )
        #expect(remainingParticipants.count == 2)
    }

    @Test("Delete Participant When Used By Settlement Throws Participant Has Financial Data")
    func deleteParticipant_whenUsedBySettlement_throwsParticipantHasFinancialData() async throws {
        let environment = try makeSUT()
        let context = environment.context
        try insertTrip(TestData.trip, into: context)
        try await environment.sut.addParticipant(TestData.participant, to: TestData.trip.id)
        try await environment.sut.addParticipant(TestData.anotherParticipant, to: TestData.trip.id)

        let trip = try #require(
            context.fetch(FetchDescriptor<TripEntity>()).first
        )
        let sender = try #require(
            trip.participants.first { $0.id == TestData.participant.id }
        )
        let receiver = try #require(
            trip.participants.first { $0.id == TestData.anotherParticipant.id }
        )
        context.insert(
            SettlementEntity(
                amountCents: 500,
                currencyCode: "COP",
                trip: trip,
                fromParticipant: sender,
                toParticipant: receiver
            )
        )
        try context.save()

        let error = await #expect(throws: RepositoryError.self) {
            try await environment.sut.deleteParticipant(id: TestData.anotherParticipant.id)
        }
        guard case .participantHasFinancialData = error else {
            Issue.record("Expected RepositoryError.participantHasFinancialData, got \(String(describing: error))")
            return
        }

        let remainingParticipants = try await environment.sut.fetchParticipants(
            tripId: TestData.trip.id
        )
        #expect(remainingParticipants.count == 2)
    }

    @Test("Delete Participant When Participant Does Not Exist Throws Not Found")
    func deleteParticipant_whenParticipantDoesNotExist_throwsNotFound() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        let error = await #expect(throws: RepositoryError.self) {
            try await sut.deleteParticipant(id: UUID())
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }
}
