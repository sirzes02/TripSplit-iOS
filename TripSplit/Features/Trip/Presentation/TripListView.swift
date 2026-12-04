//
//  TripListView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct TripListView: View {
    @State private var viewModel: TripViewModel
    @State private var showingCreateTrip = false
    @State private var tripToDelete: Trip?

    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _viewModel = State(
            initialValue: TripViewModel(
                repository: dependencies.tripRepository,
                participantRepository: dependencies.participantRepository
            )
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TripSplitScreenBackground()

                Group {
                    if viewModel.isLoading {
                        ProgressView("trips.list.loading")
                            .controlSize(.large)
                            .tint(.tripSplitBlue)
                    } else {
                        tripList
                    }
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
                    .accessibilityIdentifier("trips.list.add")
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
                TripFormView(dependencies: dependencies)
            }
            .task {
                await viewModel.loadTrips()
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
            .accessibilityIdentifier("trips.list.empty.create")
        }
    }

    private var tripList: some View {
        List {
            ForEach(viewModel.trips) { trip in
                NavigationLink {
                    TripDetailView(
                        trip: trip,
                        dependencies: dependencies
                    )
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "airplane")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 52, height: 52)
                            .background(
                                Color.accentColor.opacity(0.12),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Text(trip.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)

                                Spacer(minLength: 0)

                                Label(
                                    "\(viewModel.participantCount(for: trip.id))",
                                    systemImage: "person.2"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .accessibilityLabel("participants.list.title")
                                .accessibilityValue(
                                    "\(viewModel.participantCount(for: trip.id))"
                                )
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.quaternary, in: Capsule())
                            }

                            HStack(spacing: 4) {
                                Image(systemName: "mappin.and.ellipse")
                                Text(trip.destination)
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)

                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                Text(viewModel.formattedDateRange(for: trip))
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 6)
                }
                .accessibilityIdentifier("trip.row.\(trip.name)")
                .listRowSeparator(.hidden)
                .swipeActions {
                    Button {
                        tripToDelete = trip
                    } label: {
                        Label("general.alert.delete", systemImage: "trash")
                    }
                    .tint(.red)
                }
            }
        }
        .overlay {
            if viewModel.trips.isEmpty {
                emptyState
            }
        }
        .scrollContentBackground(.hidden)
        .listStyle(.insetGrouped)
        .listRowSpacing(8)
        .refreshable {
            await viewModel.refreshTrips()
        }
        .alert(
            "trips.delete.confirmation.title",
            isPresented: Binding(
                get: { tripToDelete != nil },
                set: { isPresented in
                    if !isPresented {
                        tripToDelete = nil
                    }
                }
            )
        ) {
            Button("general.alert.delete", role: .destructive) {
                guard let tripToDelete else { return }
                Task {
                    await viewModel.deleteTrip(tripToDelete)
                    self.tripToDelete = nil
                }
            }
            Button("general.alert.cancel", role: .cancel) {
                tripToDelete = nil
            }
        } message: {
            Text("trips.delete.confirmation.message")
        }
    }
}

#Preview("No trips") {
    TripListView(
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(trips: PreviewData.Trips.empty),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.empty,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        )
    )
}

#Preview("Several trips") {
    TripListView(
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(trips: PreviewData.Trips.all),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.all,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        )
    )
}
