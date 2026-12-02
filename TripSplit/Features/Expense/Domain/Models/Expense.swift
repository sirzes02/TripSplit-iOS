//
//  Expense.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

struct Expense: Identifiable {
    var id: UUID
    var tripId: UUID
    var description: String
    var amountCents: Int
    var currencyCode: String
    var paidByParticipantId: UUID
    var occurredAt: Date
    var createdAt: Date
    var receiptAttachmentId: UUID?
    var shares: [ExpenseShare]

    init(
        id: UUID = UUID(),
        tripId: UUID,
        description: String,
        amountCents: Int,
        currencyCode: String,
        paidByParticipantId: UUID,
        occurredAt: Date = .now,
        createdAt: Date = .now,
        receiptAttachmentId: UUID? = nil,
        shares: [ExpenseShare] = []
    ) {
        self.id = id
        self.tripId = tripId
        self.description = description
        self.amountCents = amountCents
        self.currencyCode = currencyCode
        self.paidByParticipantId = paidByParticipantId
        self.occurredAt = occurredAt
        self.createdAt = createdAt
        self.receiptAttachmentId = receiptAttachmentId
        self.shares = shares
    }
}
