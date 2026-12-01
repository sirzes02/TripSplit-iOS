//
//  ExpenseShareEntity.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation
import SwiftData

@Model
final class ExpenseShareEntity {
    @Attribute(.unique)
    var id: UUID
    
    var shareBasisPoints: Int
    var amountOwedCents: Int
    
    var expense: ExpenseEntity?
    var participant: ParticipantEntity?
    
    init(
        id: UUID = UUID(),
        shareBasisPoints: Int,
        amountOwedCents: Int,
        expense: ExpenseEntity? = nil,
        participant: ParticipantEntity? = nil
    ) {
        self.id = id
        self.shareBasisPoints = shareBasisPoints
        self.amountOwedCents = amountOwedCents
        self.expense = expense
        self.participant = participant
    }
}
