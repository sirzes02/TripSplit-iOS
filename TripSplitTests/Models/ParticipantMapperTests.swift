//
//  ParticipantMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import TripSplit

@MainActor
@Suite("ParticipantMapper")
struct ParticipantMapperTests {
    @Test("To Entity Maps All Properties And Trip Relationship")
    func toEntity_mapsAllPropertiesAndTripRelationship() {
        let tripEntity = TripMapper.toEntity(TestData.trip)
        let entity = ParticipantMapper.toEntity(
            TestData.participant,
            trip: tripEntity
        )

        #expect(entity.id == TestData.participant.id)
        #expect(entity.name == TestData.participant.name)
        #expect(entity.email == TestData.participant.email)
        #expect(entity.createdAt == TestData.participant.createdAt)
        #expect(entity.trip?.id == TestData.trip.id)
    }

    @Test("To Domain Maps All Properties")
    func toDomain_mapsAllProperties() {
        let tripEntity = TripMapper.toEntity(TestData.trip)
        let entity = ParticipantMapper.toEntity(
            TestData.participant,
            trip: tripEntity
        )
        let participant = ParticipantMapper.toDomain(entity)

        #expect(participant.id == TestData.participant.id)
        #expect(participant.name == TestData.participant.name)
        #expect(participant.email == TestData.participant.email)
        #expect(participant.createdAt == TestData.participant.createdAt)
    }
}
