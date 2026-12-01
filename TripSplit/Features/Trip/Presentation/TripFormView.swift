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
        repository: any TripRepositoryProtocol,
        onSaved: ((Trip) -> Void)? = nil
    ) {
        existingTrip = trip
        self.onSaved = onSaved
        _viewModel = State(initialValue: TripViewModel(repository: repository))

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
                    TextField("trips.create.tripDestination", text: $destination)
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
            .navigationTitle(isEditing ? "trips.edit.title" : "trips.create.title")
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
                            let trip = Trip(
                                id: existingTrip?.id ?? UUID(),
                                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                destination: destination.trimmingCharacters(in: .whitespacesAndNewlines),
                                startDate: startDate,
                                endDate: endDate,
                                createdAt: existingTrip?.createdAt ?? .now
                            )

                            if existingTrip == nil {
                                await viewModel.createTrip(trip)
                            } else {
                                await viewModel.updateTrip(trip)
                            }

                            onSaved?(trip)
                            dismiss()
                        }
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview("Create trip") {
    TripFormView(
        repository: MockTripRepository(
            trips: PreviewData.Trips.empty
        )
    )
}

#Preview("Edit trip") {
    TripFormView(
        trip: PreviewData.Trips.all[0],
        repository: MockTripRepository(
            trips: PreviewData.Trips.all
        )
    )
}
