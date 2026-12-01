//
//  TripListView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct TripListView: View {
    @State private var viewModel: TripViewModel
    @State private var showingCreateTrip: Bool = false
    private let repository: any TripRepositoryProtocol

    init(repository: any TripRepositoryProtocol) {
        self.repository = repository
        _viewModel = State(initialValue: TripViewModel(repository: repository))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("trips.list.loading")
                } else if viewModel.trips.isEmpty {
                    emptyState
                } else {
                    tripList
                }
            }
            .navigationTitle("trips.list.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreateTrip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(
                isPresented: $showingCreateTrip,
                onDismiss: {
                    Task {
                        await viewModel.loadTrips()
                    }
                }
            ) {
                TripFormView(repository: repository)
            }
            .task {
                await viewModel.loadTrips()
            }
            .alert(
                "Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: {
                        if !$0 {
                            viewModel.errorMessage = nil
                        }
                    }
                )
            ) {
                Button("trips.list.title", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("trips.list.empty.title", systemImage: "airplane")
        } description: {
            Text("trips.list.empty.description")
        } actions: {
            Button("trips.list.empty.create") {
                showingCreateTrip = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var tripList: some View {
        List {
            ForEach(viewModel.trips) { trip in
                NavigationLink {
                    TripDetailView(trip: trip, repository: repository)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(trip.name)
                            .font(.headline)

                        Label(trip.destination, systemImage: "mappin.and.ellipse")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text("\(trip.startDate.formattedDate()) – \(trip.endDate.formattedDate())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 5)
                }
                .swipeActions {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.deleteTrip(trip)
                        }
                    } label: {
                        Label("general.alert.delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

#Preview("Empty state") {
    TripListView(
        repository: MockTripRepository(
            trips: PreviewData.Trips.empty
        )
    )
}

#Preview("Multiple Trips") {
    TripListView(
        repository: MockTripRepository(
            trips: PreviewData.Trips.all
        )
    )
}
