//
//  SettlementTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("Settlement")
struct SettlementTests {
    @Test("Init Sets Provided Values")
    func init_setsProvidedValues() {
        let settlement = TestData.settlement

        #expect(settlement.id == TestData.settlement.id)
        #expect(settlement.tripId == TestData.trip.id)
        #expect(settlement.fromParticipantId == TestData.participant.id)
        #expect(settlement.toParticipantId == TestData.anotherParticipant.id)
        #expect(settlement.amountCents == 6000)
        #expect(settlement.currencyCode == "COP")
        #expect(settlement.paidAt == Date(timeIntervalSince1970: 1_800_200_000))
        #expect(settlement.note == "Dinner reimbursement")
    }

    @Test("Init Defaults Id And Paid At")
    func init_defaultsIdAndPaidAt() {
        let before = Date.now
        let settlement = Settlement(
            tripId: TestData.trip.id,
            fromParticipantId: TestData.participant.id,
            toParticipantId: TestData.anotherParticipant.id,
            amountCents: 1000,
            currencyCode: "COP"
        )

        #expect(settlement.id != UUID())
        #expect(settlement.paidAt >= before)
        #expect(settlement.note == nil)
    }
}
