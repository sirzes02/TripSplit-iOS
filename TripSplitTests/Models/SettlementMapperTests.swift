//
//  SettlementMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import TripSplit

@MainActor
@Suite("SettlementMapper")
struct SettlementMapperTests {
    @Test("To Entity Maps All Values And Relationships")
    func toEntity_mapsAllValuesAndRelationships() {
        let (trip, participants) = makeTripWithParticipants()
        let entity = SettlementMapper.toEntity(
            TestData.settlement,
            trip: trip,
            fromParticipant: participants[0],
            toParticipant: participants[1]
        )

        #expect(entity.id == TestData.settlement.id)
        #expect(entity.trip?.id == TestData.trip.id)
        #expect(entity.fromParticipant?.id == TestData.participant.id)
        #expect(entity.toParticipant?.id == TestData.anotherParticipant.id)
        #expect(entity.amountCents == TestData.settlement.amountCents)
        #expect(entity.currencyCode == TestData.settlement.currencyCode)
        #expect(entity.note == TestData.settlement.note)
    }

    @Test("To Domain Maps All Values")
    func toDomain_mapsAllValues() throws {
        let (trip, participants) = makeTripWithParticipants()
        let entity = SettlementMapper.toEntity(
            TestData.settlement,
            trip: trip,
            fromParticipant: participants[0],
            toParticipant: participants[1]
        )

        let mapped = try #require(SettlementMapper.toDomain(entity))

        #expect(mapped.id == TestData.settlement.id)
        #expect(mapped.tripId == TestData.settlement.tripId)
        #expect(mapped.fromParticipantId == TestData.settlement.fromParticipantId)
        #expect(mapped.toParticipantId == TestData.settlement.toParticipantId)
        #expect(mapped.amountCents == TestData.settlement.amountCents)
        #expect(mapped.currencyCode == TestData.settlement.currencyCode)
        #expect(mapped.paidAt == TestData.settlement.paidAt)
        #expect(mapped.note == TestData.settlement.note)
    }

    @Test("To Domain Returns Nil When Required Relationships Are Missing")
    func toDomain_returnsNilWhenRequiredRelationshipsAreMissing() {
        let entity = SettlementEntity(amountCents: 1000, currencyCode: "COP")

        #expect(SettlementMapper.toDomain(entity) == nil)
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
