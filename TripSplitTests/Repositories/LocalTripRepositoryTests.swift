//
//  LocalTripRepositoryTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import TripSplit

@MainActor
@Suite("LocalTripRepository")
struct LocalTripRepositoryTests {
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

    @Test("Fetch Trips When Database Is Empty")
    func fetchTrips_whenDatabaseIsEmpty() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let trips = try await sut.fetchTrips()

        #expect(trips.isEmpty)
    }

    @Test("Fetch Trips Returns Trips Ordered By Creation Date")
    func fetchTrips_returnsTripsOrderedByCreationDate() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)
        try await sut.saveTrip(TestData.anotherTrip)

        let trips = try await sut.fetchTrips()

        #expect(trips.count == 2)
        #expect(trips.map(\.id) == [TestData.anotherTrip.id, TestData.trip.id])
    }

    // MARK: - Save Trip

    @Test("Save Trip Inserts New Trip")
    func saveTrip_insertsNewTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)

        let trips = try await sut.fetchTrips()

        #expect(trips.count == 1)
        #expect(trips.first?.id == TestData.trip.id)
        #expect(trips.first?.name == TestData.trip.name)
    }

    @Test("Save Trip Updates Existing Trip")
    func saveTrip_updatesExistingTrip() async throws {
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

        #expect(trips.count == 1)
        #expect(trips.first?.name == "Updated Vacation")
        #expect(trips.first?.destination == "Santa Marta")
    }

    // MARK: - Delete Trip

    @Test("Delete Trip Removes Existing Trip")
    func deleteTrip_removesExistingTrip() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        try await sut.saveTrip(TestData.trip)

        try await sut.deleteTrip(id: TestData.trip.id)

        let trips = try await sut.fetchTrips()

        #expect(trips.isEmpty)
    }

    @Test("Delete Trip When Trip Does Not Exist")
    func deleteTrip_whenTripDoesNotExist() async throws {
        let environment = try makeSUT()
        let sut = environment.sut

        let error = await #expect(throws: RepositoryError.self) {
            try await sut.deleteTrip(id: UUID())
        }
        guard case .notFound = error else {
            Issue.record("Expected RepositoryError.notFound, got \(String(describing: error))")
            return
        }
    }

    // MARK: - Cascade Delete

    @Test("Delete Trip Deletes Related Participants")
    func deleteTrip_deletesRelatedParticipants() async throws {
        let environment = try makeSUT()
        let sut = environment.sut
        let context = environment.context

        // Given
        try await sut.saveTrip(TestData.trip)

        let tripDescriptor = FetchDescriptor<TripEntity>()

        let tripEntities = try context.fetch(tripDescriptor)

        guard let tripEntity = tripEntities.first else {
            Issue.record("Trip should exist")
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

        #expect(remainingTrips.isEmpty)
        #expect(remainingParticipants.isEmpty)
    }
}
