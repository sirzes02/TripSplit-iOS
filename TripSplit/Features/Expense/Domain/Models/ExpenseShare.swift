import Foundation

struct ExpenseShare: Identifiable {
    var id: UUID
    var expenseId: UUID
    var participantId: UUID
    /// Portion of the expense in basis points: 10000 is 100%, 2500 is 25%.
    var shareBasisPoints: Int
    /// Amount this participant owes, in the currency's minor unit (cents).
    var amountOwedCents: Int

    init(
        id: UUID = UUID(),
        expenseId: UUID,
        participantId: UUID,
        shareBasisPoints: Int,
        amountOwedCents: Int
    ) {
        self.id = id
        self.expenseId = expenseId
        self.participantId = participantId
        self.shareBasisPoints = shareBasisPoints
        self.amountOwedCents = amountOwedCents
    }
}
