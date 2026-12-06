import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("BalanceCalculator")
struct BalanceCalculatorTests {
    @Test("Make Debts Aggregates Multiple Expenses Into One  Debt")
    func makeDebtsAggregatesMultipleExpensesIntoOneDebt() {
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

        #expect(debts.count == 1)
        #expect(debts.first?.debtorName == "Estef")
        #expect(debts.first?.creditorName == "Dahiana")
        #expect(debts.first?.amountCents == 700_000)
        #expect(debts.first?.currencyCode == "COP")
        #expect(!(debts.first?.id.isEmpty ?? true))
    }

    @Test("Make Debts Falls Back To Equal TripSplit When Expense Has No Shares")
    func makeDebtsFallsBackToEqualTripSplitWhenExpenseHasNoShares() {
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

        #expect(debts.count == 1)
        #expect(debts.first?.debtorName == "Estef")
        #expect(debts.first?.creditorName == "Dahiana")
        #expect(debts.first?.amountCents == 50000)
    }
}
