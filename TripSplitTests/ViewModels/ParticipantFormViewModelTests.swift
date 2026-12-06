import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ParticipantFormViewModel")
struct ParticipantFormViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(
        repository: ParticipantRepositorySpy = ParticipantRepositorySpy(),
        participant: Participant? = nil
    ) -> ParticipantFormViewModel {
        ParticipantFormViewModel(
            tripId: TestData.trip.id,
            useCase: DefaultParticipantUseCase(repository: repository),
            participant: participant
        )
    }

    // MARK: - canSave

    @Test("Can Save Requires Non Blank Name")
    func canSave_requiresNonBlankName() {
        let sut = makeSUT()

        sut.name = "   "
        #expect(!sut.canSave)

        sut.name = "Laura"
        #expect(sut.canSave)
    }

    // MARK: - save

    @Test("Save New Participant Trims Name And Drops Empty Email")
    func save_newParticipant_trimsNameAndDropsEmptyEmail() async throws {
        let repository = ParticipantRepositorySpy()
        let sut = makeSUT(repository: repository)
        sut.name = "  Laura  "
        sut.email = "   "

        let didSave = await sut.save()

        let saved = try #require(repository.participants[TestData.trip.id]?.first)
        #expect(didSave)
        #expect(repository.addCallCount == 1)
        #expect(saved.name == "Laura")
        #expect(saved.email == nil)
    }

    @Test("Save Existing Participant Keeps Id And Created At")
    func save_existingParticipant_keepsIdAndCreatedAt() async throws {
        let repository = ParticipantRepositorySpy()
        repository.participants[TestData.trip.id] = [TestData.participant]
        let sut = makeSUT(repository: repository, participant: TestData.participant)
        sut.name = "Santi"

        let didSave = await sut.save()

        let saved = try #require(repository.participants[TestData.trip.id]?.first)
        #expect(didSave)
        #expect(sut.isEditing)
        #expect(repository.updateCallCount == 1)
        #expect(saved.id == TestData.participant.id)
        #expect(saved.createdAt == TestData.participant.createdAt)
        #expect(saved.name == "Santi")
    }

    @Test("Save When Repository Fails Sets Error Message")
    func save_whenRepositoryFails_setsErrorMessage() async {
        let repository = ParticipantRepositorySpy()
        repository.addError = MockRepositoryError.saveFailed
        let sut = makeSUT(repository: repository)
        sut.name = "Laura"

        let didSave = await sut.save()

        #expect(!didSave)
        #expect(!sut.isSaving)
        #expect(sut.errorMessage == String(localized: AppStrings.participantsSaveError))
    }
}
