import SwiftUI

struct ParticipantFormView: View {
    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ParticipantFormViewModel

    // MARK: - Init

    init(
        tripId: UUID,
        dependencies: AppDependencies,
        participant: Participant? = nil
    ) {
        _viewModel = State(
            initialValue: ParticipantFormViewModel(
                tripId: tripId,
                useCase: dependencies.participantUseCase,
                participant: participant
            )
        )
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                Section(AppStrings.participantsInformation) {
                    TextField(AppStrings.participantName, text: $viewModel.name)
                        .accessibilityIdentifier("participant.form.name")

                    TextField(AppStrings.participantEmail, text: $viewModel.email)
                        .accessibilityIdentifier("participant.form.email")
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .scrollContentBackground(.hidden)
            .background(TripSplitScreenBackground())
            .navigationTitle(viewModel.isEditing ? AppStrings.participantEditTitle : AppStrings.participantCreateTitle)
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
                            guard await viewModel.save() else { return }
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.canSave)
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

// MARK: - Previews

#Preview("Create participant") {
    ParticipantFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        dependencies: PreviewData.dependencies(participants: PreviewData.Participants.empty)
    )
}

#Preview("Edit participant") {
    ParticipantFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        dependencies: PreviewData.dependencies(),
        participant: PreviewData.Participants.santiago
    )
}
