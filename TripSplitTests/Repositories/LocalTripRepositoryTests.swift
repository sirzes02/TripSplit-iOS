//
//  LocalTripRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class LocalTripRepositoryTests: XCTestCase {
    // MARK: - Helpers

    private struct TestEnvironment {
        let sut: LocalTripRepository
        let container: ModelContainer
        let context: ModelContext
    }

    private func makeSUT() throws -> TestEnvironment {
        let schema = Schema([
            TripEntity.self,
            ParticipantEntity.self,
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
        let repository = LocalTripRepository(context: context)

        return TestEnvironment(
            sut: repository,
            container: container,
            context: context
        )
    }

    // MARK: - Fetch Trips

    func testFetchTrips_whenDatabaseIsEmpty() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let trips = try await sut.fetchTrips()

        XCTAssertTrue(trips.isEmpty)
    }

    func testFetchTrips_returnsTripsOrderedByCreationDate() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)
        try await sut.saveTrip(TestData.anotherTrip)

        let trips = try await sut.fetchTrips()

        XCTAssertEqual(trips.count, 2)
        XCTAssertEqual(
            trips.map(\.id),
            [TestData.anotherTrip.id, TestData.trip.id]
        )
    }

    // MARK: - Save Trip

    func testSaveTrip_insertsNewTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)

        let trips = try await sut.fetchTrips()

        XCTAssertEqual(trips.count, 1)
        XCTAssertEqual(trips.first?.id, TestData.trip.id)
        XCTAssertEqual(trips.first?.name, TestData.trip.name)
    }

    func testSaveTrip_updatesExistingTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)

        let updatedTrip = Trip(
            id: TestData.trip.id,
            name: "Updated Vacation",
            destination: "Santa Marta",
            startDate: TestData.trip.startDate,
            endDate: TestData.trip.endDate,
            createdAt: TestData.trip.createdAt
        )

        try await sut.saveTrip(updatedTrip)

        let trips = try await sut.fetchTrips()

        XCTAssertEqual(trips.count, 1)
        XCTAssertEqual(trips.first?.name, "Updated Vacation")
        XCTAssertEqual(trips.first?.destination, "Santa Marta")
    }

    // MARK: - Delete Trip

    func testDeleteTrip_removesExistingTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)

        try await sut.deleteTrip(id: TestData.trip.id)

        let trips = try await sut.fetchTrips()

        XCTAssertTrue(trips.isEmpty)
    }

    func testDeleteTrip_whenTripDoesNotExist() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        do {
            try await sut.deleteTrip(id: UUID())
            XCTFail("Expected RepositoryError.notFound")
        } catch RepositoryError.notFound {
            // Expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Cascade Delete

    func testDeleteTrip_deletesRelatedParticipants() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        // Given
        try await sut.saveTrip(TestData.trip)

        let tripDescriptor = FetchDescriptor<TripEntity>()

        let tripEntities = try context.fetch(tripDescriptor)

        guard let tripEntity = tripEntities.first else {
            XCTFail("Trip should exist")
            return
        }

        let participants = [
            ParticipantEntity(
                name: "Santiago",
                email: "santiago@example.com",
                trip: tripEntity
            ),
            ParticipantEntity(
                name: "Laura",
                email: "laura@example.com",
                trip: tripEntity
            ),
        ]

        participants.forEach(context.insert)

        try context.save()

        // When
        try await sut.deleteTrip(id: TestData.trip.id)

        // Then
        let remainingTrips = try context.fetch(
            FetchDescriptor<TripEntity>()
        )

        let remainingParticipants = try context.fetch(
            FetchDescriptor<ParticipantEntity>()
        )

        XCTAssertTrue(remainingTrips.isEmpty)
        XCTAssertTrue(remainingParticipants.isEmpty)
    }
}
