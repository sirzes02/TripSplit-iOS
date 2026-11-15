//
//  ContentView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct ContentView: View {
    let repository: any TripRepositoryProtocol
    
    var body: some View {
        TripListView(repository: repository)
    }
}

#Preview {
    ContentView(
        repository: MockTripRepository(
            trips: PreviewData.Trips.all
        )
    )
}
