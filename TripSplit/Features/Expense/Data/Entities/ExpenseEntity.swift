//
//  ExpenseEntity.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation
import SwiftData

@Model
final class ExpenseEntity {
    @Attribute(.unique)
    var id: UUID

    var descriptionText: String
    var amountCents: Int
    var currencyCode: String
    var occurredAt: Date
    var createdAt: Date

    var trip: TripEntity?
    var paidBy: ParticipantEntity?

    @Relationship(deleteRule: .cascade, inverse: \ExpenseAttachmentEntity.expense)
    var receiptAttachment: ExpenseAttachmentEntity?

    @Relationship(deleteRule: .cascade, inverse: \ExpenseShareEntity.expense)
    var shares: [ExpenseShareEntity] = []

    init(
        id: UUID = UUID(),
        descriptionText: String,
        amountCents: Int,
        currencyCode: String,
        occurredAt: Date,
        createdAt: Date,
        trip: TripEntity? = nil,
        paidBy: ParticipantEntity? = nil
    ) {
        self.id = id
        self.descriptionText = descriptionText
        self.amountCents = amountCents
        self.currencyCode = currencyCode
        self.occurredAt = occurredAt
        self.createdAt = createdAt
        self.trip = trip
        self.paidBy = paidBy
    }
}
