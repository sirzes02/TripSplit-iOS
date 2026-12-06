import Foundation
import Observation

@Observable
final class ParticipantListViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let useCase: any ParticipantUseCaseProtocol

    // MARK: - State

    private(set) var state: LoadState<[Participant]> = .idle

    /// One-shot alert message for load and delete failures.
    var errorMessage: String?

    var participants: [Participant] {
        state.value ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    // MARK: - Init

    init(tripId: UUID, useCase: any ParticipantUseCaseProtocol) {
        self.tripId = tripId
        self.useCase = useCase
    }

    // MARK: - Actions

    func load() async {
        await fetchParticipants(showLoading: true)
    }

    func refresh() async {
        await fetchParticipants(showLoading: false)
    }

    func delete(_ participant: Participant) async {
        errorMessage = nil

        do {
            try await useCase.deleteParticipant(id: participant.id)
            state = .loaded(participants.filter { $0.id != participant.id })
        } catch is CancellationError {
            return
        } catch RepositoryError.participantHasFinancialData {
            errorMessage = String(localized: AppStrings.participantsDeleteHasFinancialDataError)
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .participantsDelete
            )
        }
    }

    // MARK: - Private Methods

    private func fetchParticipants(showLoading: Bool) async {
        let previousState = state
        if showLoading {
            state = .loading
        }
        errorMessage = nil

        do {
            let participants = try await useCase.fetchParticipants(tripId: tripId)
            state = .loaded(participants)
        } catch is CancellationError {
            state = previousState
        } catch {
            // A failed silent refresh keeps the participants already on screen.
            state = showLoading ? .failed(AppError.from(error)) : previousState
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .participantsLoad
            )
        }
    }
}
