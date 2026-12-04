//
//  ParticipantFormView.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import SwiftUI

struct ParticipantFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ParticipantViewModel

    @State private var name: String
    @State private var email: String

    private let tripId: UUID
    private let existingParticipant: Participant?

    private var isEditing: Bool {
        existingParticipant != nil
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(
        tripId: UUID,
        dependencies: AppDependencies,
        participant: Participant? = nil
    ) {
        self.tripId = tripId
        existingParticipant = participant

        _viewModel = State(
            initialValue: ParticipantViewModel(
                repository: dependencies.participantRepository,
                useCase: dependencies.participantUseCase
            )
        )
        _name = State(initialValue: participant?.name ?? "")
        _email = State(initialValue: participant?.email ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(AppStrings.participantsInformation) {
                    TextField(AppStrings.participantName, text: $name)
                        .accessibilityIdentifier("participant.form.name")

                    TextField(AppStrings.participantEmail, text: $email)
                        .accessibilityIdentifier("participant.form.email")
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .scrollContentBackground(.hidden)
            .background(TripSplitScreenBackground())
            .navigationTitle(isEditing ? AppStrings.participantEditTitle : AppStrings.participantCreateTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.generalCancel) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(AppStrings.generalSave) {
                        Task {
                            let cleanedName = name.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                            let cleanedEmail = email.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )

                            let didSave: Bool
                            if let existingParticipant {
                                let updatedParticipant = Participant(
                                    id: existingParticipant.id,
                                    name: cleanedName,
                                    email: cleanedEmail.isEmpty ? nil : cleanedEmail,
                                    createdAt: existingParticipant.createdAt
                                )

                                didSave = await viewModel.updateParticipant(
                                    updatedParticipant,
                                    for: tripId
                                )
                            } else {
                                didSave = await viewModel.addParticipant(
                                    name: cleanedName,
                                    email: cleanedEmail.isEmpty ? nil : cleanedEmail,
                                    to: tripId
                                )
                            }

                            guard didSave else { return }
                            dismiss()
                        }
                    }
                    .disabled(!isValid || viewModel.isSaving)
                    .accessibilityIdentifier("participant.form.save")
                }
            }
            .alert(
                AppStrings.errorTitle,
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.errorMessage = nil
                        }
                    }
                )
            ) {
                Button(AppStrings.generalAccept, role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}

#Preview("Create participant") {
    ParticipantFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.empty,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        )
    )
}

#Preview("Edit participant") {
    ParticipantFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.all,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        ),
        participant: PreviewData.Participants.santiago
    )
}
