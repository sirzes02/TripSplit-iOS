//
//  LocalParticipantRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class LocalParticipantRepositoryTests: XCTestCase {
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

    func testFetchParticipants_whenDatabaseIsEmpty() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context
        try insertTrip(TestData.trip, into: context)

        let participants = try await sut.fetchParticipants(
            tripId: TestData.trip.id
        )

        XCTAssertTrue(participants.isEmpty)
    }

    func testFetchParticipants_returnsOnlyParticipantsFromRequestedTrip() async throws {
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

        XCTAssertEqual(participants.count, 1)
        XCTAssertEqual(
            participants.first?.id,
            TestData.participant.id
        )
    }

    func testFetchParticipants_ordersByCreationDate() async throws {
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

        XCTAssertEqual(
            participants.map(\.id),
            [earlierParticipant.id, laterParticipant.id]
        )
    }

    func testFetchParticipantCounts_returnsCountsForRequestedTripsInOneOperation() async throws {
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

        XCTAssertEqual(counts[TestData.trip.id], 2)
        XCTAssertEqual(counts[TestData.anotherTrip.id], 0)
    }

    // MARK: - Add Participant

    func testAddParticipant_insertsParticipantToTrip() async throws {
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

        XCTAssertEqual(participants.count, 1)
        XCTAssertEqual(
            participants.first?.id,
            TestData.participant.id
        )
    }

    func testAddParticipant_whenTripDoesNotExist_throwsNotFound() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        do {
            try await sut.addParticipant(
                TestData.participant,
                to: UUID()
            )

            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Update Participant

    func testUpdateParticipant_updatesExistingParticipant() async throws {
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

        XCTAssertEqual(participants.count, 1)
        XCTAssertEqual(participants.first?.name, "Santiago Updated")
        XCTAssertEqual(
            participants.first?.email,
            "updated@example.com"
        )
    }

    func testUpdateParticipant_whenParticipantDoesNotExist_throwsNotFound() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        do {
            try await sut.updateParticipant(TestData.participant)

            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Delete Participant

    func testDeleteParticipant_removesExistingParticipant() async throws {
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

        XCTAssertTrue(participants.isEmpty)
    }

    func testDeleteParticipant_whenUsedByExpense_throwsParticipantHasFinancialData() async throws {
        let environment = try makeSUT()
        let context = environment.context
        try insertTrip(TestData.trip, into: context)
        try await environment.sut.addParticipant(TestData.participant, to: TestData.trip.id)
        try await environment.sut.addParticipant(TestData.anotherParticipant, to: TestData.trip.id)

        let trip = try XCTUnwrap(
            context.fetch(FetchDescriptor<TripEntity>()).first
        )
        let payer = try XCTUnwrap(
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

        do {
            try await environment.sut.deleteParticipant(id: TestData.participant.id)
            XCTFail("Expected RepositoryError.participantHasFinancialData")
        } catch RepositoryError.participantHasFinancialData {
            // Expected.
        }

        let remainingParticipants = try await environment.sut.fetchParticipants(
            tripId: TestData.trip.id
        )
        XCTAssertEqual(remainingParticipants.count, 2)
    }

    func testDeleteParticipant_whenParticipantDoesNotExist_throwsNotFound() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        do {
            try await sut.deleteParticipant(id: UUID())

            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
