//
//  ExpenseAttachmentEntity.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation
import SwiftData

@Model
final class ExpenseAttachmentEntity {
    @Attribute(.unique)
    var id: UUID

    var mimeType: String
    var createdAt: Date

    var expense: ExpenseEntity?

    init(
        id: UUID = UUID(),
        mimeType: String,
        createdAt: Date = .now,
        expense: ExpenseEntity? = nil
    ) {
        self.id = id
        self.mimeType = mimeType
        self.createdAt = createdAt
        self.expense = expense
    }
}
