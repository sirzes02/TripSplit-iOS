//
//  SettlementTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

@testable import TripSplit
import XCTest

final class SettlementTests: XCTestCase {
    func testInit_setsProvidedValues() {
        let settlement = TestData.settlement

        XCTAssertEqual(settlement.id, TestData.settlement.id)
        XCTAssertEqual(settlement.tripId, TestData.trip.id)
        XCTAssertEqual(settlement.fromParticipantId, TestData.participant.id)
        XCTAssertEqual(settlement.toParticipantId, TestData.anotherParticipant.id)
        XCTAssertEqual(settlement.amountCents, 6000)
        XCTAssertEqual(settlement.currencyCode, "COP")
        XCTAssertEqual(settlement.paidAt, Date(timeIntervalSince1970: 1_800_200_000))
        XCTAssertEqual(settlement.note, "Dinner reimbursement")
    }

    func testInit_defaultsIdAndPaidAt() {
        let before = Date.now
        let settlement = Settlement(
            tripId: TestData.trip.id,
            fromParticipantId: TestData.participant.id,
            toParticipantId: TestData.anotherParticipant.id,
            amountCents: 1000,
            currencyCode: "COP"
        )

        XCTAssertNotEqual(settlement.id, UUID())
        XCTAssertGreaterThanOrEqual(settlement.paidAt, before)
        XCTAssertNil(settlement.note)
    }
}
