import SwiftUI

struct TripFormView: View {
    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TripFormViewModel

    private let onSaved: ((Trip) -> Void)?

    // MARK: - Init

    init(
        trip: Trip? = nil,
        dependencies: AppDependencies,
        onSaved: ((Trip) -> Void)? = nil
    ) {
        self.onSaved = onSaved
        _viewModel = State(
            initialValue: TripFormViewModel(useCase: dependencies.tripUseCase, trip: trip)
        )
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                Section(AppStrings.tripsInformation) {
                    TextField(AppStrings.tripsName, text: $viewModel.name)
                        .accessibilityIdentifier("trip.form.name")
                    TextField(AppStrings.tripsDestination, text: $viewModel.destination)
                        .accessibilityIdentifier("trip.form.destination")
                }

                Section(AppStrings.tripsDates) {
                    DatePicker(
                        AppStrings.tripsStartDate,
                        selection: $viewModel.startDate,
                        displayedComponents: .date
                    )
                    DatePicker(
                        AppStrings.tripsEndDate,
                        selection: $viewModel.endDate,
                        in: viewModel.startDate...,
                        displayedComponents: .date
                    )
                }
            }
            .scrollContentBackground(.hidden)
            .background(TripSplitScreenBackground())
            .navigationTitle(viewModel.isEditing ? AppStrings.tripsEditTitle : AppStrings.tripsCreateTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.generalCancel) {
                        dismiss()
                    }
                    .accessibilityIdentifier("trip.form.cancel")
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(AppStrings.generalSave) {
                        Task {
                            guard let trip = await viewModel.save() else { return }
                            onSaved?(trip)
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("trip.form.save")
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

#Preview("Create trip") {
    TripFormView(
        dependencies: PreviewData.dependencies(
            trips: PreviewData.Trips.empty,
            participants: PreviewData.Participants.empty
        )
    )
}

#Preview("Edit trip") {
    TripFormView(
        trip: PreviewData.Trips.sanAndres,
        dependencies: PreviewData.dependencies()
    )
}
