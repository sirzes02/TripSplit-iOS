import Foundation
@testable import TripSplit
import XCTest

final class BalanceCalculatorTests: XCTestCase {
    func testMakeDebtsAggregatesMultipleExpensesIntoOneDebt() {
        let tripId = UUID()
        let payer = Participant(name: "Dahiana")
        let debtor = Participant(name: "Estef")

        let firstExpenseId = UUID()
        let secondExpenseId = UUID()

        let firstExpense = Expense(
            id: firstExpenseId,
            tripId: tripId,
            description: "Hotel",
            amountCents: 100_000,
            currencyCode: "COP",
            paidByParticipantId: payer.id,
            shares: [
                ExpenseShare(
                    expenseId: firstExpenseId,
                    participantId: debtor.id,
                    shareBasisPoints: 10000,
                    amountOwedCents: 100_000
                ),
            ]
        )

        let secondExpense = Expense(
            id: secondExpenseId,
            tripId: tripId,
            description: "Food",
            amountCents: 600_000,
            currencyCode: "COP",
            paidByParticipantId: payer.id,
            shares: [
                ExpenseShare(
                    expenseId: secondExpenseId,
                    participantId: debtor.id,
                    shareBasisPoints: 10000,
                    amountOwedCents: 600_000
                ),
            ]
        )

        let debts = BalanceCalculator.makeDebts(
            expenses: [firstExpense, secondExpense],
            settlements: [],
            participants: [payer, debtor]
        )

        XCTAssertEqual(debts.count, 1)
        XCTAssertEqual(debts.first?.debtorName, "Estef")
        XCTAssertEqual(debts.first?.creditorName, "Dahiana")
        XCTAssertEqual(debts.first?.amountCents, 700_000)
        XCTAssertEqual(debts.first?.currencyCode, "COP")
        XCTAssertFalse(debts.first?.id.isEmpty ?? true)
    }

    func testMakeDebtsFallsBackToEqualTripSplitWhenExpenseHasNoShares() {
        let tripId = UUID()
        let payer = Participant(name: "Dahiana")
        let debtor = Participant(name: "Estef")
        let expense = Expense(
            tripId: tripId,
            description: "Dinner",
            amountCents: 100_000,
            currencyCode: "COP",
            paidByParticipantId: payer.id
        )

        let debts = BalanceCalculator.makeDebts(
            expenses: [expense],
            settlements: [],
            participants: [payer, debtor]
        )

        XCTAssertEqual(debts.count, 1)
        XCTAssertEqual(debts.first?.debtorName, "Estef")
        XCTAssertEqual(debts.first?.creditorName, "Dahiana")
        XCTAssertEqual(debts.first?.amountCents, 50000)
    }
}
