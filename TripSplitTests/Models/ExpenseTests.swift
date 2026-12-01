//
//  ExpenseTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

@testable import TripSplit
import XCTest

final class ExpenseTests: XCTestCase {
    func testInit_setsProvidedValues() {
        let expense = TestData.expense

        XCTAssertEqual(expense.id, TestData.expense.id)
        XCTAssertEqual(expense.tripId, TestData.trip.id)
        XCTAssertEqual(expense.description, "Dinner")
        XCTAssertEqual(expense.amountCents, 12000)
        XCTAssertEqual(expense.currencyCode, "COP")
        XCTAssertEqual(expense.paidByParticipantId, TestData.participant.id)
        XCTAssertEqual(expense.occurredAt, Date(timeIntervalSince1970: 1_800_100_000))
        XCTAssertEqual(expense.createdAt, Date(timeIntervalSince1970: 1_800_100_100))
        XCTAssertEqual(expense.shares.count, 2)
    }

    func testInit_defaultsIdDatesAndShares() {
        let before = Date.now
        let expense = Expense(
            tripId: TestData.trip.id,
            description: "Taxi",
            amountCents: 2000,
            currencyCode: "COP",
            paidByParticipantId: TestData.participant.id
        )

        XCTAssertNotEqual(expense.id, UUID())
        XCTAssertGreaterThanOrEqual(expense.createdAt, before)
        XCTAssertGreaterThanOrEqual(expense.occurredAt, before)
        XCTAssertTrue(expense.shares.isEmpty)
    }
}

final class ExpenseShareTests: XCTestCase {
    func testInit_setsProvidedValues() {
        let share = TestData.expenseShare

        XCTAssertEqual(share.id, TestData.expenseShare.id)
        XCTAssertEqual(share.expenseId, TestData.expense.id)
        XCTAssertEqual(share.participantId, TestData.participant.id)
        XCTAssertEqual(share.shareBasisPoints, 5000)
        XCTAssertEqual(share.amountOwedCents, 6000)
    }
}
