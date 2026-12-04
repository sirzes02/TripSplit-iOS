//
//  ParticipantViewModel.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ParticipantViewModel {
    private let useCase: any ParticipantUseCaseProtocol

    private(set) var participants: [Participant] = []
    private(set) var isLoading = false
    private(set) var isSaving = false

    var errorMessage: String?

    init(
        repository: any ParticipantRepositoryProtocol,
        useCase: (any ParticipantUseCaseProtocol)? = nil
    ) {
        self.useCase = useCase ?? DefaultParticipantUseCase(repository: repository)
    }

    func loadParticipants(for tripID: UUID) async {
        _ = await fetchParticipants(for: tripID, showLoading: true)
    }

    func refreshParticipants(for tripID: UUID) async {
        _ = await fetchParticipants(for: tripID, showLoading: false)
    }

    func addParticipant(name: String, email: String?, to tripID: UUID) async -> Bool {
        let participant = Participant(
            name: name,
            email: email?.isEmpty == true ? nil : email
        )

        guard !isSaving else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            try await useCase.addParticipant(participant, to: tripID)
            return await fetchParticipants(for: tripID, showLoading: false)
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

    func updateParticipant(_ participant: Participant, for tripID: UUID) async -> Bool {
        guard !isSaving else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            try await useCase.updateParticipant(participant)
            return await fetchParticipants(for: tripID, showLoading: false)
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

    func deleteParticipant(id: UUID, from _: UUID) async {
        do {
            try await useCase.deleteParticipant(id: id)
            participants.removeAll { $0.id == id }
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

    private func fetchParticipants(for tripID: UUID, showLoading: Bool) async -> Bool {
        if showLoading {
            isLoading = true
        }
        defer {
            if showLoading {
                isLoading = false
            }
        }

        errorMessage = nil

        do {
            participants = try await useCase.fetchParticipants(tripId: tripID)
            return true
        } catch is CancellationError {
            return false
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .participantsLoad
            )
            return false
        }
    }
}
