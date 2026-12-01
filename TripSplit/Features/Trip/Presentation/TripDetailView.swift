import SwiftUI

struct TripDetailView: View {
    @State private var trip: Trip
    @State private var showingEditTrip = false

    private let tripRepository: any TripRepositoryProtocol
    private let participantRepository: any ParticipantRepositoryProtocol

    init(
        trip: Trip,
        tripRepository: any TripRepositoryProtocol,
        participantRepository: any ParticipantRepositoryProtocol
    ) {
        _trip = State(initialValue: trip)
        self.tripRepository = tripRepository
        self.participantRepository = participantRepository
    }

    var body: some View {
        Form {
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

            Section("participants.list.title") {
                NavigationLink("participants.list.open") {
                    ParticipantListView(
                        tripId: trip.id,
                        repository: participantRepository
                    )
                }
            }
        }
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
                repository: tripRepository,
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
            tripRepository: MockTripRepository(
                trips: PreviewData.Trips.all
            ),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.all,
                tripId: PreviewData.Trips.sanAndres.id
            )
        )
    }
}
