import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("TripFormViewModel")
struct TripFormViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(
        repository: TripRepositorySpy,
        trip: Trip? = nil
    ) -> TripFormViewModel {
        TripFormViewModel(
            useCase: DefaultTripUseCase(
                tripRepository: repository,
                participantRepository: ParticipantRepositorySpy()
            ),
            trip: trip
        )
    }

    // MARK: - Validation

    @Test("Cannot Save With Blank Name")
    func canSave_whenNameIsBlank() {
        let sut = makeSUT(repository: TripRepositorySpy())
        sut.name = "   "
        sut.destination = "Madrid"

        #expect(!sut.canSave)
    }

    @Test("Cannot Save When End Date Is Before Start Date")
    func canSave_whenEndDateIsBeforeStartDate() {
        let sut = makeSUT(repository: TripRepositorySpy())
        sut.name = "Europa"
        sut.destination = "Madrid"
        sut.startDate = .now
        sut.endDate = .now.addingTimeInterval(-86400)

        #expect(!sut.canSave)
    }

    // MARK: - Save

    @Test("Save Creates Trip With Trimmed Values")
    func save_whenCreatingTrip() async throws {
        let repository = TripRepositorySpy()
        let sut = makeSUT(repository: repository)
        sut.name = "  Europa "
        sut.destination = " Madrid "

        let savedTrip = try #require(await sut.save())

        #expect(repository.saveCallCount == 1)
        #expect(savedTrip.name == "Europa")
        #expect(savedTrip.destination == "Madrid")
        #expect(sut.errorMessage == nil)
    }

    @Test("Save Keeps Identity When Editing Trip")
    func save_whenEditingTrip() async throws {
        let repository = TripRepositorySpy()
        let sut = makeSUT(repository: repository, trip: TestData.trip)
        sut.name = "Renamed"

        let savedTrip = try #require(await sut.save())

        #expect(sut.isEditing)
        #expect(savedTrip.id == TestData.trip.id)
        #expect(savedTrip.createdAt == TestData.trip.createdAt)
        #expect(savedTrip.name == "Renamed")
    }

    @Test("Save When Repository Fails")
    func save_whenRepositoryFails() async {
        let repository = TripRepositorySpy()
        repository.saveError = MockRepositoryError.saveFailed
        let sut = makeSUT(repository: repository, trip: TestData.trip)

        let savedTrip = await sut.save()

        #expect(savedTrip == nil)
        #expect(repository.saveCallCount == 1)
        #expect(sut.errorMessage == String(localized: AppStrings.tripsSaveError))
    }
}
