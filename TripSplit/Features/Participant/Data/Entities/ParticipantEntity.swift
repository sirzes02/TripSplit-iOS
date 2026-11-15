//
//  ParticipantEntity.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData

@Model
final class ParticipantEntity {
    @Attribute(.unique)
    var id: UUID
    
    var name: String
    var email: String?
    var createdAt: Date
    var trip: TripEntity?
    
    init(
        id: UUID = UUID(),
        name: String,
        email: String? = nil,
        createdAt: Date = .now,
        trip: TripEntity? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.createdAt = createdAt
        self.trip = trip
    }
}
