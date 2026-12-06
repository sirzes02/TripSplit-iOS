import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ExpenseShareCalculator")
struct ExpenseShareCalculatorTests {
    // MARK: - equalBasisPoints

    @Test("Equal Basis Points Gives Remainder To First Participants")
    func equalBasisPoints_givesRemainderToFirstParticipants() {
        #expect(ExpenseShareCalculator.equalBasisPoints(count: 3) == [3334, 3333, 3333])
    }

    @Test("Equal Basis Points For Zero Participants Is Empty")
    func equalBasisPoints_forZeroParticipants_isEmpty() {
        #expect(ExpenseShareCalculator.equalBasisPoints(count: 0).isEmpty)
    }

    // MARK: - makeShares

    @Test("Make Shares Adds Up To The Expense Amount")
    func makeShares_addsUpToTheExpenseAmount() {
        let participantIds = [UUID(), UUID(), UUID()]

        let shares = ExpenseShareCalculator.makeShares(
            expenseId: UUID(),
            amountCents: 100,
            participantIds: participantIds,
            basisPoints: [3333, 3333, 3334]
        )

        #expect(shares.map(\.participantId) == participantIds)
        #expect(shares.map(\.amountOwedCents) == [33, 33, 34])
        #expect(shares.reduce(0) { $0 + $1.amountOwedCents } == 100)
    }

    @Test("Make Shares Without Participants Is Empty")
    func makeShares_withoutParticipants_isEmpty() {
        let shares = ExpenseShareCalculator.makeShares(
            expenseId: UUID(),
            amountCents: 100,
            participantIds: [],
            basisPoints: []
        )

        #expect(shares.isEmpty)
    }
}
