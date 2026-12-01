//
//  SettlementEntity.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation
import SwiftData

@Model
final class SettlementEntity {
    @Attribute(.unique)
    var id: UUID
    
    var amountCents: Int
    var currencyCode: String
    var paidAt: Date
    var note: String?
    
    var trip: TripEntity?
    var fromParticipant: ParticipantEntity?
    var toParticipant: ParticipantEntity?
    
    init(
        id: UUID = UUID(),
        amountCents: Int,
        currencyCode: String,
        paidAt: Date = .now,
        note: String? = nil,
        trip: TripEntity? = nil,
        fromParticipant: ParticipantEntity? = nil,
        toParticipant: ParticipantEntity? = nil
    ) {
        self.id = id
        self.amountCents = amountCents
        self.currencyCode = currencyCode
        self.paidAt = paidAt
        self.note = note
        self.trip = trip
        self.fromParticipant = fromParticipant
        self.toParticipant = toParticipant
    }
}
