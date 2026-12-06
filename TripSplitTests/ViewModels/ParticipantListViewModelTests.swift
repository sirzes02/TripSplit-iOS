import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ParticipantListViewModel")
struct ParticipantListViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(repository: ParticipantRepositorySpy) -> ParticipantListViewModel {
        ParticipantListViewModel(
            tripId: TestData.trip.id,
            useCase: DefaultParticipantUseCase(repository: repository)
        )
    }

    private func makeRepository() -> ParticipantRepositorySpy {
        let repository = ParticipantRepositorySpy()
        repository.participants[TestData.trip.id] = [TestData.participant, TestData.anotherParticipant]
        return repository
    }

    // MARK: - load

    @Test("Load Shows Participants")
    func load_showsParticipants() async {
        let repository = makeRepository()
        let sut = makeSUT(repository: repository)

        await sut.load()

        #expect(sut.participants.map(\.id) == [TestData.participant.id, TestData.anotherParticipant.id])
        #expect(!sut.isLoading)
        #expect(sut.errorMessage == nil)
    }

    // MARK: - refresh

    @Test("Refresh When Fetch Fails Keeps Previous Participants")
    func refresh_whenFetchFails_keepsPreviousParticipants() async {
        let repository = makeRepository()
        let sut = makeSUT(repository: repository)
        await sut.load()

        repository.fetchError = MockRepositoryError.fetchFailed
        await sut.refresh()

        #expect(sut.participants.count == 2)
        #expect(sut.errorMessage == String(localized: AppStrings.participantsLoadError))
    }

    // MARK: - delete

    @Test("Delete Removes Participant")
    func delete_removesParticipant() async {
        let repository = makeRepository()
        let sut = makeSUT(repository: repository)
        await sut.load()

        await sut.delete(TestData.anotherParticipant)

        #expect(sut.participants.map(\.id) == [TestData.participant.id])
        #expect(repository.deleteCallCount == 1)
        #expect(sut.errorMessage == nil)
    }

    @Test("Delete When Participant Has Financial Data Shows Specific Message")
    func delete_whenParticipantHasFinancialData_showsSpecificMessage() async {
        let repository = makeRepository()
        repository.deleteError = RepositoryError.participantHasFinancialData
        let sut = makeSUT(repository: repository)
        await sut.load()

        await sut.delete(TestData.participant)

        #expect(sut.participants.count == 2)
        #expect(sut.errorMessage == String(localized: AppStrings.participantsDeleteHasFinancialDataError))
    }
}
