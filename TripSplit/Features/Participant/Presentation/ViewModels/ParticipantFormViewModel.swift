import Foundation
import Observation

@Observable
final class ParticipantFormViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let useCase: any ParticipantUseCaseProtocol
    private let existingParticipant: Participant?

    // MARK: - State

    var name: String
    var email: String

    private(set) var isSaving = false
    var errorMessage: String?

    var isEditing: Bool {
        existingParticipant != nil
    }

    var canSave: Bool {
        !trimmedName.isEmpty && !isSaving
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var normalizedEmail: String? {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedEmail.isEmpty ? nil : trimmedEmail
    }

    // MARK: - Init

    init(
        tripId: UUID,
        useCase: any ParticipantUseCaseProtocol,
        participant: Participant? = nil
    ) {
        self.tripId = tripId
        self.useCase = useCase
        existingParticipant = participant
        name = participant?.name ?? ""
        email = participant?.email ?? ""
    }

    // MARK: - Actions

    func save() async -> Bool {
        guard canSave else { return false }

        isSaving = true
        defer { isSaving = false }

        errorMessage = nil

        do {
            if let existingParticipant {
                let participant = Participant(
                    id: existingParticipant.id,
                    name: trimmedName,
                    email: normalizedEmail,
                    createdAt: existingParticipant.createdAt
                )
                try await useCase.updateParticipant(participant)
            } else {
                let participant = Participant(name: trimmedName, email: normalizedEmail)
                try await useCase.addParticipant(participant, to: tripId)
            }
            return true
        } catch is CancellationError {
            return false
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .participantsSave
            )
            return false
        }
    }
}
