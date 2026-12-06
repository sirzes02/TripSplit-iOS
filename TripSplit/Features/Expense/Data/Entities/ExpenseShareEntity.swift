import Foundation
import SwiftData

typealias ExpenseShareEntity = TripSplitSchemaV1.ExpenseShareEntity

extension TripSplitSchemaV1 {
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
}
