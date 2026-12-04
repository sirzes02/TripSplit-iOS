//
//  TripViewModelTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

@testable import TripSplit
import XCTest

@MainActor
final class TripViewModelTests: XCTestCase {
    // MARK: - Load Trips

    func testLoadTrips_whenRepositorySucceeds() async {
        let repository = MockTripRepository()
        repository.trips = [TestData.trip, TestData.anotherTrip]

        let sut = TripViewModel(repository: repository)

        await sut.loadTrips()

        XCTAssertEqual(sut.trips.count, 2)
        XCTAssertEqual(sut.trips.map(\.id), [
            TestData.trip.id,
            TestData.anotherTrip.id,
        ])
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
        XCTAssertEqual(repository.fetchCallCount, 1)
    }

    func testLoadTrips_whenRepositoryReturnsEmptyList() async {
        let repository = MockTripRepository()
        let sut = TripViewModel(repository: repository)

        await sut.loadTrips()

        XCTAssertTrue(sut.trips.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
        XCTAssertEqual(repository.fetchCallCount, 1)
    }

    func testLoadTrips_whenRepositoryFails() async {
        let repository = MockTripRepository()
        repository.fetchError = MockRepositoryError.fetchFailed

        let sut = TripViewModel(repository: repository)

        await sut.loadTrips()

        XCTAssertTrue(sut.trips.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(sut.errorMessage, String(localized: AppStrings.tripsLoadError))
    }

    func testLoadTrips_fetchesParticipantCountsInOneOperation() async {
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

        XCTAssertEqual(
            sut.participantCount(for: TestData.trip.id),
            1
        )
        XCTAssertEqual(
            sut.participantCount(for: TestData.anotherTrip.id),
            1
        )
        XCTAssertEqual(participantRepository.fetchParticipantCountsCallCount, 1)
        XCTAssertEqual(participantRepository.fetchCallCount, 0)
    }

    // MARK: - Create Trip

    func testCreateTrip_whenRepositorySucceeds() async {
        let repository = MockTripRepository()
        let sut = TripViewModel(repository: repository)

        _ = await sut.createTrip(TestData.trip)

        XCTAssertEqual(repository.saveCallCount, 1)
        XCTAssertEqual(repository.fetchCallCount, 1)
        XCTAssertEqual(sut.trips.count, 1)
        XCTAssertEqual(sut.trips.first?.id, TestData.trip.id)
        XCTAssertNil(sut.errorMessage)
    }

    func testCreateTrip_whenRepositoryFails() async {
        let repository = MockTripRepository()
        repository.saveError = MockRepositoryError.saveFailed

        let sut = TripViewModel(repository: repository)

        _ = await sut.createTrip(TestData.trip)

        XCTAssertEqual(repository.saveCallCount, 1)
        XCTAssertEqual(repository.fetchCallCount, 0)
        XCTAssertTrue(sut.trips.isEmpty)
        XCTAssertEqual(sut.errorMessage, String(localized: AppStrings.tripsSaveError))
    }

    // MARK: - Delete Trip

    func testDeleteTrip_whenRepositorySucceeds() async {
        let repository = MockTripRepository()
        repository.trips = [
            TestData.trip,
            TestData.anotherTrip,
        ]

        let sut = TripViewModel(repository: repository)
        await sut.loadTrips()

        await sut.deleteTrip(TestData.trip)

        XCTAssertEqual(repository.deleteCallCount, 1)
        XCTAssertEqual(repository.fetchCallCount, 1)
        XCTAssertEqual(sut.trips.count, 1)
        XCTAssertEqual(sut.trips.first?.id, TestData.anotherTrip.id)
        XCTAssertNil(sut.errorMessage)
    }

    func testDeleteTrip_whenRepositoryFails() async {
        let repository = MockTripRepository()
        repository.trips = [
            TestData.trip,
            TestData.anotherTrip,
        ]
        repository.deleteError = MockRepositoryError.deleteFailed

        let sut = TripViewModel(repository: repository)

        await sut.deleteTrip(TestData.trip)

        XCTAssertEqual(repository.deleteCallCount, 1)
        XCTAssertEqual(repository.fetchCallCount, 0)
        XCTAssertEqual(sut.trips.count, 0)
        XCTAssertEqual(sut.errorMessage, String(localized: AppStrings.tripsDeleteError))
    }
}
