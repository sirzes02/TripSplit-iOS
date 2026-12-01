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

    init(tripId: UUID, repository: any ParticipantRepositoryProtocol, participant: Participant? = nil) {
        self.tripId = tripId
        existingParticipant = participant

        _viewModel = State(initialValue: ParticipantViewModel(repository: repository))
        _name = State(initialValue: participant?.name ?? "")
        _email = State(initialValue: participant?.email ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("participants.form.information") {
                    TextField("participants.for.name", text: $name)

                    TextField("participants.for.email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .navigationTitle(isEditing ? "participants.form.editTitle" : "participants.form.createTitle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("general.alert.cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("general.alert.save") {
                        Task {
                            let cleanedName = name.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                            let cleanedEmail = email.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )

                            if let existingParticipant {
                                let updatedParticipant = Participant(
                                    id: existingParticipant.id,
                                    name: cleanedName,
                                    email: cleanedEmail.isEmpty ? nil : cleanedEmail,
                                    createdAt: existingParticipant.createdAt
                                )

                                await viewModel.updateParticipant(
                                    updatedParticipant,
                                    for: tripId
                                )
                            } else {
                                await viewModel.addParticipant(
                                    name: cleanedName,
                                    email: cleanedEmail.isEmpty ? nil : cleanedEmail,
                                    to: tripId
                                )
                            }

                            dismiss()
                        }
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview("Create participant") {
    ParticipantFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        repository: MockParticipantRepository(
            participants: PreviewData.Participants.empty,
            tripId: PreviewData.Trips.sanAndres.id
        )
    )
}

#Preview("Edit participant") {
    ParticipantFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        repository: MockParticipantRepository(
            participants: PreviewData.Participants.all,
            tripId: PreviewData.Trips.sanAndres.id
        ),
        participant: PreviewData.Participants.santiago
    )
}
