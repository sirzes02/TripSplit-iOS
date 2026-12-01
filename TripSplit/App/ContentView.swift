//
//  ContentView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct ContentView: View {
    let tripRepository: any TripRepositoryProtocol
    let participantRepository: any ParticipantRepositoryProtocol

    var body: some View {
        TripListView(
            tripRepository: tripRepository,
            participantRepository: participantRepository
        )
    }
}

#Preview("Content") {
    ContentView(
        tripRepository: MockTripRepository(
            trips: PreviewData.Trips.all
        ),
        participantRepository: MockParticipantRepository(
            participants: PreviewData.Participants.all,
            tripId: PreviewData.Trips.sanAndres.id
        )
    )
}
