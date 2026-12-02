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
    @State private var hasStarted = false

    var body: some View {
        Group {
            if hasStarted {
                TripListView(
                    tripRepository: tripRepository,
                    participantRepository: participantRepository
                )
            } else {
                WelcomeView {
                    hasStarted = true
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: hasStarted)
    }
}

private struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Spacer(minLength: 24)

                Image("TripSplitBrand")
                    .resizable()
                    .scaledToFit()
                    .frame(width: min(geometry.size.width * 0.58, 250))
                    .accessibilityLabel("TripSplit")

                Text("welcome.tagline")
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.top, 18)

                Spacer(minLength: 32)

                VStack(spacing: 12) {
                    Button(action: onStart) {
                        Text("welcome.start")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)

                    Button("welcome.signIn") {}
                        .font(.body)
                        .buttonStyle(.plain)
                        .foregroundStyle(.blue)
                        .disabled(true)
                        .accessibilityHint("welcome.signIn.disabledHint")
                }
                .padding(.horizontal, 12)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom == 0 ? 20 : 12, 12))
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: .systemBackground))
        }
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
