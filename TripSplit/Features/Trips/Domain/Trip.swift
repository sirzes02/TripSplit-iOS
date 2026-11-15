//
//  Trip.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

struct Trip: Identifiable {
    var id: UUID
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var createdAt: Date = .now
    
    init(
        id: UUID = UUID(),
        name: String,
        destination: String,
        startDate: Date,
        endDate: Date,
        createdAt: Date
    ) {
        self.id = id
        self.name = name
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = createdAt
    }
}
