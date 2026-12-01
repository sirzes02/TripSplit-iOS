//
//  Participant.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

struct Participant: Identifiable {
    var id: UUID
    var name: String
    var email: String?
    var createdAt: Date

    init(id: UUID = UUID(), name: String, email: String? = nil, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.email = email
        self.createdAt = createdAt
    }
}
