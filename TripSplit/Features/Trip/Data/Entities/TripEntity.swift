//
//  TripEntity.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData

@Model
final class TripEntity {
    @Attribute(.unique)
    var id: UUID
    
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade, inverse: \ParticipantEntity.trip)
    var participants: [ParticipantEntity] = []
    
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
