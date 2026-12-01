//
//  Settlement.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

struct Settlement: Identifiable {
    var id: UUID
    var tripId: UUID
    var fromParticipantId: UUID
    var toParticipantId: UUID
    var amountCents: Int
    var currencyCode: String
    var paidAt: Date
    var note: String?

    init(
        id: UUID = UUID(),
        tripId: UUID,
        fromParticipantId: UUID,
        toParticipantId: UUID,
        amountCents: Int,
        currencyCode: String,
        paidAt: Date = .now,
        note: String? = nil
    ) {
        self.id = id
        self.tripId = tripId
        self.fromParticipantId = fromParticipantId
        self.toParticipantId = toParticipantId
        self.amountCents = amountCents
        self.currencyCode = currencyCode
        self.paidAt = paidAt
        self.note = note
    }
}
