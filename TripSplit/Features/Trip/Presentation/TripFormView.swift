//
//  TripFormView.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import SwiftUI

struct TripFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TripViewModel

    @State private var name: String
    @State private var destination: String
    @State private var startDate: Date
    @State private var endDate: Date

    private let existingTrip: Trip?
    private let onSaved: ((Trip) -> Void)?

    private var isEditing: Bool {
        existingTrip != nil
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            endDate >= startDate
    }

    init(
        trip: Trip? = nil,
        dependencies: AppDependencies,
        onSaved: ((Trip) -> Void)? = nil
    ) {
        existingTrip = trip
        self.onSaved = onSaved
        _viewModel = State(
            initialValue: TripViewModel(
                repository: dependencies.tripRepository,
                participantRepository: dependencies.participantRepository
            )
        )

        _name = State(initialValue: trip?.name ?? "")
        _destination = State(initialValue: trip?.destination ?? "")
        _startDate = State(initialValue: trip?.startDate ?? .now)
        _endDate = State(initialValue: trip?.endDate ?? .now)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("trips.create.tripInformation") {
                    TextField("trips.create.tripName", text: $name)
                        .accessibilityIdentifier("trip.form.name")
                    TextField("trips.create.tripDestination", text: $destination)
                        .accessibilityIdentifier("trip.form.destination")
                }

                Section("trips.create.tripDates") {
                    DatePicker(
                        "trips.create.startDateTrip",
                        selection: $startDate,
                        displayedComponents: .date
                    )
                    DatePicker(
                        "trips.create.endDateTrip",
                        selection: $endDate,
                        in: startDate...,
                        displayedComponents: .date
                    )
                }
            }
            .scrollContentBackground(.hidden)
            .background(TripSplitScreenBackground())
            .navigationTitle(isEditing ? "trips.edit.title" : "trips.create.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("general.alert.cancel") {
                        dismiss()
                    }
                    .accessibilityIdentifier("trip.form.cancel")
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("general.alert.save") {
                        Task {
                            let trip = Trip(
                                id: existingTrip?.id ?? UUID(),
                                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                destination: destination.trimmingCharacters(in: .whitespacesAndNewlines),
                                startDate: startDate,
                                endDate: endDate,
                                createdAt: existingTrip?.createdAt ?? .now
                            )

                            let didSave: Bool = if existingTrip == nil {
                                await viewModel.createTrip(trip)
                            } else {
                                await viewModel.updateTrip(trip)
                            }

                            guard didSave else { return }
                            onSaved?(trip)
                            dismiss()
                        }
                    }
                    .disabled(!isValid || viewModel.isSaving)
                    .accessibilityIdentifier("trip.form.save")
                }
            }
            .alert(
                "Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.errorMessage = nil
                        }
                    }
                )
            ) {
                Button("general.alert.accept", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}

#Preview("Create trip") {
    TripFormView(
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(
                trips: PreviewData.Trips.empty
            ),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.empty,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        )
    )
}

#Preview("Edit trip") {
    TripFormView(
        trip: PreviewData.Trips.all[0],
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(
                trips: PreviewData.Trips.all
            ),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.all,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        )
    )
}
