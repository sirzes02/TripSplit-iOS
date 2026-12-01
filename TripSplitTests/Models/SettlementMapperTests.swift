//
//  SettlementMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class SettlementMapperTests: XCTestCase {
    func testToEntity_mapsAllValuesAndRelationships() {
        let (trip, participants) = makeTripWithParticipants()
        let entity = SettlementMapper.toEntity(
            TestData.settlement,
            trip: trip,
            fromParticipant: participants[0],
            toParticipant: participants[1]
        )

        XCTAssertEqual(entity.id, TestData.settlement.id)
        XCTAssertEqual(entity.trip?.id, TestData.trip.id)
        XCTAssertEqual(entity.fromParticipant?.id, TestData.participant.id)
        XCTAssertEqual(entity.toParticipant?.id, TestData.anotherParticipant.id)
        XCTAssertEqual(entity.amountCents, TestData.settlement.amountCents)
        XCTAssertEqual(entity.currencyCode, TestData.settlement.currencyCode)
        XCTAssertEqual(entity.note, TestData.settlement.note)
    }

    func testToDomain_mapsAllValues() throws {
        let (trip, participants) = makeTripWithParticipants()
        let entity = SettlementMapper.toEntity(
            TestData.settlement,
            trip: trip,
            fromParticipant: participants[0],
            toParticipant: participants[1]
        )

        let mapped = try XCTUnwrap(SettlementMapper.toDomain(entity))

        XCTAssertEqual(mapped.id, TestData.settlement.id)
        XCTAssertEqual(mapped.tripId, TestData.settlement.tripId)
        XCTAssertEqual(mapped.fromParticipantId, TestData.settlement.fromParticipantId)
        XCTAssertEqual(mapped.toParticipantId, TestData.settlement.toParticipantId)
        XCTAssertEqual(mapped.amountCents, TestData.settlement.amountCents)
        XCTAssertEqual(mapped.currencyCode, TestData.settlement.currencyCode)
        XCTAssertEqual(mapped.paidAt, TestData.settlement.paidAt)
        XCTAssertEqual(mapped.note, TestData.settlement.note)
    }

    func testToDomain_returnsNilWhenRequiredRelationshipsAreMissing() {
        let entity = SettlementEntity(amountCents: 1000, currencyCode: "COP")

        XCTAssertNil(SettlementMapper.toDomain(entity))
    }

    private func makeTripWithParticipants() -> (TripEntity, [ParticipantEntity]) {
        let trip = TripMapper.toEntity(TestData.trip)
        let participants = [
            ParticipantMapper.toEntity(TestData.participant, trip: trip),
            ParticipantMapper.toEntity(TestData.anotherParticipant, trip: trip),
        ]
        trip.participants = participants
        return (trip, participants)
    }
}
