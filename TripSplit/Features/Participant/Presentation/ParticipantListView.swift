//
//  ParticipantListView.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import SwiftUI

struct ParticipantListView: View {
    @State private var viewModel: ParticipantViewModel
    @State private var showingCreateParticipant = false
    @State private var participantToEdit: Participant?
    @State private var participantToDelete: Participant?

    private let tripId: UUID
    private let dependencies: AppDependencies

    init(tripId: UUID, dependencies: AppDependencies) {
        self.tripId = tripId
        self.dependencies = dependencies

        _viewModel = State(
            initialValue: ParticipantViewModel(
                repository: dependencies.participantRepository,
                useCase: dependencies.participantUseCase
            )
        )
    }

    var body: some View {
        ZStack {
            TripSplitScreenBackground()

            Group {
                if viewModel.isLoading {
                    ProgressView(AppStrings.participantsLoading)
                        .controlSize(.large)
                        .tint(.tripSplitBlue)
                } else {
                    participantList
                }
            }
        }
        .navigationTitle(AppStrings.participantsTitle)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingCreateParticipant = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("participants.list.add")
            }
        }
        .sheet(
            isPresented: $showingCreateParticipant,
            onDismiss: {
                Task {
                    await viewModel.loadParticipants(for: tripId)
                }
            },
            content: {
                ParticipantFormView(
                    tripId: tripId,
                    dependencies: dependencies
                )
            }
        )
        .sheet(
            item: $participantToEdit,
            onDismiss: {
                Task {
                    await viewModel.loadParticipants(for: tripId)
                }
            },
            content: { participant in
                ParticipantFormView(
                    tripId: tripId,
                    dependencies: dependencies,
                    participant: participant
                )
            }
        )
        .task {
            await viewModel.loadParticipants(for: tripId)
        }
        .alert(
            AppStrings.errorTitle,
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: {
                    if !$0 {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button(AppStrings.generalCancel, role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                AppStrings.participantsEmptyTitle,
                systemImage: "person.2"
            )
        } description: {
            Text(AppStrings.participantsEmptyDescription)
        } actions: {
            Button(AppStrings.participantsEmptyAdd) {
                showingCreateParticipant = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var participantList: some View {
        List {
            ForEach(
                Array(viewModel.participants.enumerated()),
                id: \.element.id
            ) { index, participant in
                Button {
                    participantToEdit = participant
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "person.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                            .background(.quaternary, in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(participant.name)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)

                            if let email = participant.email {
                                Text(email)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }

                        Spacer(minLength: 0)

                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                }
                .buttonStyle(.plain)
                .listRowSeparator(index == 0 ? .hidden : .visible, edges: .top)
                .listRowSeparator(
                    index == viewModel.participants.count - 1 ? .hidden : .visible,
                    edges: .bottom
                )
                .swipeActions {
                    Button {
                        participantToDelete = participant
                    } label: {
                        Label(AppStrings.generalDelete, systemImage: "trash")
                    }
                    .tint(.red)
                }
            }
        }
        .overlay {
            if viewModel.participants.isEmpty {
                emptyState
            }
        }
        .scrollContentBackground(.hidden)
        .listStyle(.insetGrouped)
        .listRowSpacing(8)
        .refreshable {
            await viewModel.refreshParticipants(for: tripId)
        }
        .alert(
            AppStrings.participantsDeleteTitle,
            isPresented: Binding(
                get: { participantToDelete != nil },
                set: { isPresented in
                    if !isPresented {
                        participantToDelete = nil
                    }
                }
            )
        ) {
            Button(AppStrings.generalDelete, role: .destructive) {
                guard let participantToDelete else { return }
                Task {
                    await viewModel.deleteParticipant(
                        id: participantToDelete.id,
                        from: tripId
                    )
                    self.participantToDelete = nil
                }
            }
            Button(AppStrings.generalCancel, role: .cancel) {
                participantToDelete = nil
            }
        } message: {
            Text(AppStrings.participantsDeleteMessage)
        }
    }
}

#Preview("No participants") {
    NavigationStack {
        ParticipantListView(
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
}

#Preview("Several participants") {
    NavigationStack {
        ParticipantListView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: AppDependencies(
                tripRepository: MockTripRepository(),
                participantRepository: MockParticipantRepository(
                    participants: PreviewData.Participants.all,
                    tripId: PreviewData.Trips.sanAndres.id
                ),
                expenseRepository: MockExpenseRepository(),
                settlementRepository: MockSettlementRepository()
            )
        )
    }
}
