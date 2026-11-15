//
//  TripListView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct TripListView: View {
    @State private var viewModel: TripViewModel
    @State private var showingCreateTrip: Bool = false
    
    init(repository: any TripRepositoryProtocol) {
        _viewModel = State(initialValue: TripViewModel(repository: repository))
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Cargando viajes...")
                } else if viewModel.trips.isEmpty{
                    emptyState
                } else {
                    tripList
                }
            }
            .navigationTitle("Mis viajes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreateTrip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateTrip) {
                CreateTripView { trip in
                    await viewModel.createTrip(trip)
                }
            }
            .task {
                await viewModel.loadTrips()
            }
            .alert(
                "Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("Aceptar", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
    
    private var emptyState: some View {
        ContentUnavailableView {
            Label("Todavía no tienes viajes", systemImage: "airplane")
        } description: {
            Text("Crea un viaje y empieza a organizar los gastos con tus amigos.")
        } actions: {
            Button("Crear mi primer viaje") {
                showingCreateTrip = true
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var tripList: some View {
        List {
            ForEach(viewModel.trips) { trip in
                NavigationLink {
                    Text(trip.name)
                        .navigationTitle(trip.name)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(trip.name)
                            .font(.headline)
                        
                        Label(trip.destination, systemImage: "mappin.and.ellipse")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        Text("\(trip.startDate.formatted(date: .abbreviated, time: .omitted)) – \(trip.endDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 5)
                }
                .swipeActions {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.deleteTrip(trip)
                        }
                    } label: {
                        Label("Eliminar", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

#Preview("Empty state") {
    TripListView(
        repository: MockTripRepository(
            trips: PreviewData.Trips.empty
        )
    )
}

#Preview("Multiple Trips") {
    TripListView(
        repository: MockTripRepository(
            trips: PreviewData.Trips.all
        )
    )
}
