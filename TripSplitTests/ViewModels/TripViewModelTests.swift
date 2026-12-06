//
//  TripViewModelTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("TripViewModel")
struct TripViewModelTests {
    // MARK: - Load Trips

    @Test("Load Trips When Repository Succeeds")
    func loadTrips_whenRepositorySucceeds() async {
        let repository = MockTripRepository()
        repository.trips = [TestData.trip, TestData.anotherTrip]

        let sut = TripViewModel(repository: repository)

        await sut.loadTrips()

        #expect(sut.trips.count == 2)
        #expect(sut.trips.map(\.id) == [
            TestData.trip.id,
            TestData.anotherTrip.id,
        ])
        #expect(!sut.isLoading)
        #expect(sut.errorMessage == nil)
        #expect(repository.fetchCallCount == 1)
    }

    @Test("Load Trips When Repository Returns Empty List")
    func loadTrips_whenRepositoryReturnsEmptyList() async {
        let repository = MockTripRepository()
        let sut = TripViewModel(repository: repository)

        await sut.loadTrips()

        #expect(sut.trips.isEmpty)
        #expect(!sut.isLoading)
        #expect(sut.errorMessage == nil)
        #expect(repository.fetchCallCount == 1)
    }

    @Test("Load Trips When Repository Fails")
    func loadTrips_whenRepositoryFails() async {
        let repository = MockTripRepository()
        repository.fetchError = MockRepositoryError.fetchFailed

        let sut = TripViewModel(repository: repository)

        await sut.loadTrips()

        #expect(sut.trips.isEmpty)
        #expect(!sut.isLoading)
        #expect(sut.errorMessage == String(localized: AppStrings.tripsLoadError))
    }

    @Test("Load Trips Fetches Participant Counts In One Operation")
    func loadTrips_fetchesParticipantCountsInOneOperation() async {
        let repository = MockTripRepository()
        repository.trips = [TestData.trip, TestData.anotherTrip]

        let participantRepository = MockParticipantRepository()
        participantRepository.participants[TestData.trip.id] = [
            TestData.participant,
        ]
        participantRepository.participants[TestData.anotherTrip.id] = [
            TestData.anotherParticipant,
        ]

        let sut = TripViewModel(
            repository: repository,
            participantRepository: participantRepository
        )

        await sut.loadTrips()

        #expect(sut.participantCount(for: TestData.trip.id) == 1)
        #expect(sut.participantCount(for: TestData.anotherTrip.id) == 1)
        #expect(participantRepository.fetchParticipantCountsCallCount == 1)
        #expect(participantRepository.fetchCallCount == 0)
    }

    // MARK: - Create Trip

    @Test("Create Trip When Repository Succeeds")
    func createTrip_whenRepositorySucceeds() async {
        let repository = MockTripRepository()
        let sut = TripViewModel(repository: repository)

        _ = await sut.createTrip(TestData.trip)

        #expect(repository.saveCallCount == 1)
        #expect(repository.fetchCallCount == 1)
        #expect(sut.trips.count == 1)
        #expect(sut.trips.first?.id == TestData.trip.id)
        #expect(sut.errorMessage == nil)
    }

    @Test("Create Trip When Repository Fails")
    func createTrip_whenRepositoryFails() async {
        let repository = MockTripRepository()
        repository.saveError = MockRepositoryError.saveFailed

        let sut = TripViewModel(repository: repository)

        _ = await sut.createTrip(TestData.trip)

        #expect(repository.saveCallCount == 1)
        #expect(repository.fetchCallCount == 0)
        #expect(sut.trips.isEmpty)
        #expect(sut.errorMessage == String(localized: AppStrings.tripsSaveError))
    }

    // MARK: - Delete Trip

    @Test("Delete Trip When Repository Succeeds")
    func deleteTrip_whenRepositorySucceeds() async {
        let repository = MockTripRepository()
        repository.trips = [
            TestData.trip,
            TestData.anotherTrip,
        ]

        let sut = TripViewModel(repository: repository)
        await sut.loadTrips()

        await sut.deleteTrip(TestData.trip)

        #expect(repository.deleteCallCount == 1)
        #expect(repository.fetchCallCount == 1)
        #expect(sut.trips.count == 1)
        #expect(sut.trips.first?.id == TestData.anotherTrip.id)
        #expect(sut.errorMessage == nil)
    }

    @Test("Delete Trip When Repository Fails")
    func deleteTrip_whenRepositoryFails() async {
        let repository = MockTripRepository()
        repository.trips = [
            TestData.trip,
            TestData.anotherTrip,
        ]
        repository.deleteError = MockRepositoryError.deleteFailed

        let sut = TripViewModel(repository: repository)

        await sut.deleteTrip(TestData.trip)

        #expect(repository.deleteCallCount == 1)
        #expect(repository.fetchCallCount == 0)
        #expect(sut.trips.isEmpty)
        #expect(sut.errorMessage == String(localized: AppStrings.tripsDeleteError))
    }
}
