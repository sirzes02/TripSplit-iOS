//
//  TripSplitApp.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
import SwiftUI

@main
@MainActor
struct TripSplitApp: App {
    private let dependencies: DependencyContainer

    init() {
        do {
            dependencies = try DependencyContainer()
        } catch {
            fatalError("failed to initialize dependencies: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                tripRepository: dependencies.tripRepository,
                participantRepository: dependencies.participantRepository
            )
            .environment(
                \.modelContext,
                dependencies.modelContainer.mainContext
            )
        }
        .modelContainer(dependencies.modelContainer)
    }
}
