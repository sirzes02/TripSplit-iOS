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
                participantRepository: dependencies.participantRepository,
                useCase: dependencies.tripUseCase
            )
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TripSplitScreenBackground()

                Group {
                    if viewModel.isLoading {
                        ProgressView(AppStrings.tripsLoading)
                            .controlSize(.large)
                            .tint(.tripSplitBlue)
                    } else {
                        tripList
                    }
                }
            }
            .navigationTitle(AppStrings.tripsTitle)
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
                },
                content: {
                    TripFormView(dependencies: dependencies)
                }
            )
            .task {
                await viewModel.loadTrips()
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

    private var emptyState: some View {
        ContentUnavailableView {
            Label(AppStrings.tripsEmptyTitle, systemImage: "airplane")
        } description: {
            Text(AppStrings.tripsEmptyDescription)
        } actions: {
            Button(AppStrings.tripsEmptyCreate) {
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
                                .accessibilityLabel(AppStrings.participantsTitle)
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
                        Label(AppStrings.generalDelete, systemImage: "trash")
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
            AppStrings.tripsDeleteConfirmationTitle,
            isPresented: Binding(
                get: { tripToDelete != nil },
                set: { isPresented in
                    if !isPresented {
                        tripToDelete = nil
                    }
                }
            )
        ) {
            Button(AppStrings.generalDelete, role: .destructive) {
                guard let tripToDelete else { return }
                Task {
                    await viewModel.deleteTrip(tripToDelete)
                    self.tripToDelete = nil
                }
            }
            Button(AppStrings.generalCancel, role: .cancel) {
                tripToDelete = nil
            }
        } message: {
            Text(AppStrings.tripsDeleteConfirmationMessage)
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
