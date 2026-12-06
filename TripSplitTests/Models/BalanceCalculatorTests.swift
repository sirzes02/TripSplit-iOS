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
                )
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
                )
            ]
        )

        let debts = BalanceCalculator.makeDebts(
            expenses: [firstExpense, secondExpense],
            settlements: []
        )

        #expect(debts.count == 1)
        #expect(debts.first?.debtorId == debtor.id)
        #expect(debts.first?.creditorId == payer.id)
        #expect(debts.first?.amountCents == 700_000)
        #expect(debts.first?.currencyCode == "COP")
    }

    @Test("Make Debts Ignores Expenses Without Shares")
    func makeDebtsIgnoresExpensesWithoutShares() {
        let tripId = UUID()
        let payer = Participant(name: "Dahiana")
        let expense = Expense(
            tripId: tripId,
            description: "Dinner",
            amountCents: 100_000,
            currencyCode: "COP",
            paidByParticipantId: payer.id
        )

        let debts = BalanceCalculator.makeDebts(
            expenses: [expense],
            settlements: []
        )

        #expect(debts.isEmpty)
    }

    @Test("Make Debts With No Expenses Returns Empty")
    func makeDebts_withNoExpenses_returnsEmpty() {
        let debts = BalanceCalculator.makeDebts(expenses: [], settlements: [])

        #expect(debts.isEmpty)
    }

    @Test("Make Debts With Partial Settlement Reduces Debt")
    func makeDebts_withPartialSettlement_reducesDebt() {
        let creditor = UUID()
        let debtor = UUID()
        let expense = makeExpense(paidBy: creditor, amountCents: 6000, owedBy: [(debtor, 6000)])
        let settlement = Settlement(
            tripId: TestData.trip.id,
            fromParticipantId: debtor,
            toParticipantId: creditor,
            amountCents: 2000,
            currencyCode: "COP"
        )

        let debts = BalanceCalculator.makeDebts(expenses: [expense], settlements: [settlement])

        #expect(debts == [Debt(debtorId: debtor, creditorId: creditor, amountCents: 4000, currencyCode: "COP")])
    }

    @Test("Make Debts With Full Settlement Returns No Debts")
    func makeDebts_withFullSettlement_returnsNoDebts() {
        let creditor = UUID()
        let debtor = UUID()
        let expense = makeExpense(paidBy: creditor, amountCents: 6000, owedBy: [(debtor, 6000)])
        let settlement = Settlement(
            tripId: TestData.trip.id,
            fromParticipantId: debtor,
            toParticipantId: creditor,
            amountCents: 6000,
            currencyCode: "COP"
        )

        let debts = BalanceCalculator.makeDebts(expenses: [expense], settlements: [settlement])

        #expect(debts.isEmpty)
    }

    @Test("Make Debts Keeps Currencies Separate")
    func makeDebts_keepsCurrenciesSeparate() {
        let creditor = UUID()
        let debtor = UUID()
        let expenses = [
            makeExpense(paidBy: creditor, amountCents: 1000, currencyCode: "USD", owedBy: [(debtor, 1000)]),
            makeExpense(paidBy: creditor, amountCents: 50000, currencyCode: "COP", owedBy: [(debtor, 50000)])
        ]

        let debts = BalanceCalculator.makeDebts(expenses: expenses, settlements: [])

        #expect(debts.map(\.currencyCode) == ["COP", "USD"])
        #expect(debts.map(\.amountCents) == [50000, 1000])
    }

    @Test("Make Debts With Several Debtors Settles Each With Creditor")
    func makeDebts_withSeveralDebtors_settlesEachWithCreditor() {
        let payer = UUID()
        let firstDebtor = UUID()
        let secondDebtor = UUID()
        let expense = makeExpense(
            paidBy: payer,
            amountCents: 300,
            owedBy: [(payer, 100), (firstDebtor, 100), (secondDebtor, 100)]
        )

        let debts = BalanceCalculator.makeDebts(expenses: [expense], settlements: [])

        #expect(Set(debts) == [
            Debt(debtorId: firstDebtor, creditorId: payer, amountCents: 100, currencyCode: "COP"),
            Debt(debtorId: secondDebtor, creditorId: payer, amountCents: 100, currencyCode: "COP")
        ])
        #expect(debts.reduce(0) { $0 + $1.amountCents } == 200)
    }

    @Test("Make Debts Cross Expenses Net Out")
    func makeDebts_crossExpensesNetOut() {
        let first = UUID()
        let second = UUID()
        let expenses = [
            makeExpense(paidBy: first, amountCents: 100, owedBy: [(second, 100)]),
            makeExpense(paidBy: second, amountCents: 40, owedBy: [(first, 40)])
        ]

        let debts = BalanceCalculator.makeDebts(expenses: expenses, settlements: [])

        #expect(debts == [Debt(debtorId: second, creditorId: first, amountCents: 60, currencyCode: "COP")])
    }

    // MARK: - Helpers

    private func makeExpense(
        paidBy payerId: UUID,
        amountCents: Int,
        currencyCode: String = "COP",
        owedBy shares: [(participantId: UUID, amountCents: Int)]
    ) -> Expense {
        let expenseId = UUID()
        return Expense(
            id: expenseId,
            tripId: TestData.trip.id,
            description: "Expense",
            amountCents: amountCents,
            currencyCode: currencyCode,
            paidByParticipantId: payerId,
            shares: shares.map {
                ExpenseShare(
                    expenseId: expenseId,
                    participantId: $0.participantId,
                    shareBasisPoints: $0.amountCents * ExpenseShareCalculator.fullBasisPoints / amountCents,
                    amountOwedCents: $0.amountCents
                )
            }
        )
    }
}
