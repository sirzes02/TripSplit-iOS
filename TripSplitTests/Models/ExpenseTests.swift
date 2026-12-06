//
//  ExpenseTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("Expense")
struct ExpenseTests {
    @Test("Init sets Provided Values")
    func init_setsProvidedValues() {
        let expense = TestData.expense

        #expect(expense.id == TestData.expense.id)
        #expect(expense.tripId == TestData.trip.id)
        #expect(expense.description == "Dinner")
        #expect(expense.amountCents == 12000)
        #expect(expense.currencyCode == "COP")
        #expect(expense.paidByParticipantId == TestData.participant.id)
        #expect(expense.occurredAt == Date(timeIntervalSince1970: 1_800_100_000))
        #expect(expense.createdAt == Date(timeIntervalSince1970: 1_800_100_100))
        #expect(expense.shares.count == 2)
    }

    @Test("Init defaults Id Dates And Shares")
    func init_defaultsIdDatesAndShares() {
        let before = Date.now
        let expense = Expense(
            tripId: TestData.trip.id,
            description: "Taxi",
            amountCents: 2000,
            currencyCode: "COP",
            paidByParticipantId: TestData.participant.id
        )

        #expect(expense.id != UUID())
        #expect(expense.createdAt >= before)
        #expect(expense.occurredAt >= before)
        #expect(expense.shares.isEmpty)
    }
}

@MainActor
@Suite("ExpenseShare")
struct ExpenseShareTests {
    @Test("Init sets Provided Values")
    func init_setsProvidedValues() {
        let share = TestData.expenseShare

        #expect(share.id == TestData.expenseShare.id)
        #expect(share.expenseId == TestData.expense.id)
        #expect(share.participantId == TestData.participant.id)
        #expect(share.shareBasisPoints == 5000)
        #expect(share.amountOwedCents == 6000)
    }
}
