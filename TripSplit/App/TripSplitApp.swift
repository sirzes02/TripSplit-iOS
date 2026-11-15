//
//  TripSplitApp.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI
import SwiftData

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
            ContentView(repository: dependencies.tripRepository)
                .environment(
                    \.modelContext,
                     dependencies.modelContainer.mainContext
                )
        }
        .modelContainer(dependencies.modelContainer)
    }
}
