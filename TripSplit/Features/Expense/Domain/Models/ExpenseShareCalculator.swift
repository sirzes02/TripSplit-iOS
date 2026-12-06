import Foundation

/// Splits an expense amount into shares expressed in basis points (10000 = 100%).
enum ExpenseShareCalculator {
    static let fullBasisPoints = 10000

    /// Splits 100% across `count` participants, giving the remainder to the first ones.
    static func equalBasisPoints(count: Int) -> [Int] {
        guard count > 0 else { return [] }

        let base = fullBasisPoints / count
        let remainder = fullBasisPoints % count
        return (0 ..< count).map { base + ($0 < remainder ? 1 : 0) }
    }

    /// Converts basis points into cents. The last share absorbs rounding so the shares
    /// always add up to `amountCents`.
    static func makeShares(
        expenseId: UUID,
        amountCents: Int,
        participantIds: [UUID],
        basisPoints: [Int]
    ) -> [ExpenseShare] {
        var allocatedCents = 0
        let entries = Array(zip(participantIds, basisPoints))

        return entries.enumerated().map { index, entry in
            let amountOwedCents: Int
            if index == entries.count - 1 {
                amountOwedCents = amountCents - allocatedCents
            } else {
                amountOwedCents = amountCents * entry.1 / fullBasisPoints
                allocatedCents += amountOwedCents
            }

            return ExpenseShare(
                expenseId: expenseId,
                participantId: entry.0,
                shareBasisPoints: entry.1,
                amountOwedCents: amountOwedCents
            )
        }
    }
}
