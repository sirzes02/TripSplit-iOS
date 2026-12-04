import SwiftUI

struct TripDetailView: View {
    @State private var trip: Trip
    @State private var showingEditTrip = false

    private let dependencies: AppDependencies

    init(trip: Trip, dependencies: AppDependencies) {
        _trip = State(initialValue: trip)
        self.dependencies = dependencies
    }

    var body: some View {
        Form {
            Section {
                TripSplitSectionHeader(
                    "trips.create.tripInformation",
                    subtitle: "trips.create.tripDestination"
                )
                .listRowBackground(Color.clear)
            }

            Section("trips.create.tripInformation") {
                LabeledContent("trips.create.tripName", value: trip.name)
                LabeledContent("trips.create.tripDestination", value: trip.destination)
            }

            Section("trips.create.tripDates") {
                LabeledContent(
                    "trips.create.startDateTrip",
                    value: trip.startDate.formattedDate()
                )
                LabeledContent(
                    "trips.create.endDateTrip",
                    value: trip.endDate.formattedDate()
                )
            }

            Section {
                NavigationLink {
                    ParticipantListView(
                        tripId: trip.id,
                        dependencies: dependencies
                    )
                } label: {
                    Label("participants.list.open", systemImage: "person.2.fill")
                }
            } header: {
                Label("participants.list.title", systemImage: "person.2")
            }

            Section("expenses.list.open") {
                NavigationLink {
                    ExpenseListView(
                        tripId: trip.id,
                        dependencies: dependencies
                    )
                } label: {
                    Label(
                        "expenses.list.open",
                        systemImage: "creditcard"
                    )
                }
            }

            Section("balances.title") {
                NavigationLink {
                    BalanceView(
                        tripId: trip.id,
                        dependencies: dependencies
                    )
                } label: {
                    Label("balances.open", systemImage: "arrow.left.arrow.right")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(TripSplitScreenBackground())
        .navigationTitle(trip.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingEditTrip = true
                } label: {
                    Label("trips.edit.title", systemImage: "pencil")
                }
            }
        }
        .sheet(isPresented: $showingEditTrip) {
            TripFormView(
                trip: trip,
                dependencies: dependencies,
                onSaved: { updatedTrip in
                    trip = updatedTrip
                }
            )
        }
    }
}

#Preview("Trip details") {
    NavigationStack {
        TripDetailView(
            trip: PreviewData.Trips.sanAndres,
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
}
