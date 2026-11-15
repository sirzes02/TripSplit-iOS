//
//  CreateTripView.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftUI

struct CreateTripView: View {
    @Environment(\.dismiss) private var dissmis
    @State private var name: String = ""
    @State private var destination: String = ""
    @State private var startDate: Date = .now
    @State private var endDate: Date = .now
    
    let onSave: (Trip) async -> Void
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        endDate >= startDate
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Información del viaje") {
                    TextField("Nombre del viaje", text: $name)
                    TextField("Destino", text: $destination)
                }
                
                Section("Fechas") {
                    DatePicker("Fecha de inicio", selection: $startDate, displayedComponents: .date)
                    DatePicker("Fecha de finalización", selection: $startDate, in: startDate..., displayedComponents: .date)
                }
            }
            .navigationTitle("Nuevo viaje")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dissmis()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        Task {
                            let trip = Trip(
                                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                destination: destination.trimmingCharacters(in: .whitespacesAndNewlines),
                                startDate: startDate,
                                endDate: endDate,
                            )
                            
                            await onSave(trip)
                            dissmis()
                        }
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    CreateTripView(onSave: {_ in })
}
