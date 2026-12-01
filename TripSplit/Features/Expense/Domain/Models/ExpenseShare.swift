//
//  ExpenseShare.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

struct ExpenseShare: Identifiable {
    var id: UUID
    var expenseId: UUID
    var participantId: UUID
    /// 10000 represents 100%; 2500 represents 25%
    var shareBasisPoints: Int
    /// Final import assigned, save in minimun currency value
    var amountOwedCents: Int
    
    init(
        id: UUID = UUID(),
        expenseId: UUID,
        participantId: UUID,
        shareBasisPoints: Int,
        amountOwedCents: Int)
    {
        self.id = id
        self.expenseId = expenseId
        self.participantId = participantId
        self.shareBasisPoints = shareBasisPoints
        self.amountOwedCents = amountOwedCents
    }
}
