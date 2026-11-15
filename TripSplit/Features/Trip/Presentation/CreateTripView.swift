//
//  CreateTripView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct CreateTripView: View {
    @Environment(\.dismiss) private var dissmis
    @State private var name: String = ""
    @State private var destination: String = ""
    @State private var startDate: Date = .now
    @State private var endDate: Date = .now

    let onSave: (Trip) async -> Void

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            endDate >= startDate
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("trips.create.tripInformation") {
                    TextField("trips.create.tripName", text: $name)
                    TextField("trips.create.tripDestination", text: $destination)
                }

                Section("trips.create.tripDates") {
                    DatePicker("trips.create.startDateTrip",
                               selection: $startDate,
                               displayedComponents: .date)
                    DatePicker("trips.create.endDateTrip",
                               selection: $endDate,
                               in: startDate...,
                               displayedComponents: .date)
                }
            }
            .navigationTitle("trips.create.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("general.alert.cancel") {
                        dissmis()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("general.alert.save") {
                        Task {
                            let trip = Trip(
                                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                destination: destination.trimmingCharacters(in: .whitespacesAndNewlines),
                                startDate: startDate,
                                endDate: endDate
                            )

                            await onSave(trip)
                            dissmis()
                        }
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    CreateTripView(onSave: { _ in })
}
