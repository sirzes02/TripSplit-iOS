import SwiftUI

struct TripDetailView: View {
    @State private var trip: Trip
    @State private var showingEditTrip = false

    private let repository: any TripRepositoryProtocol

    init(trip: Trip, repository: any TripRepositoryProtocol) {
        _trip = State(initialValue: trip)
        self.repository = repository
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
                repository: repository,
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
            repository: MockTripRepository(trips: PreviewData.Trips.all)
        )
    }
}
