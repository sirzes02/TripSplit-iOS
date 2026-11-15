//
//  ParticipantMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class ParticipantMapperTests: XCTestCase {
    func testToEntity_mapsAllPropertiesAndTripRelationship() {
        let tripEntity = TripMapper.toEntity(TestData.trip)
        let entity = ParticipantMapper.toEntity(
            TestData.participant,
            trip: tripEntity
        )

        XCTAssertEqual(entity.id, TestData.participant.id)
        XCTAssertEqual(entity.name, TestData.participant.name)
        XCTAssertEqual(entity.email, TestData.participant.email)
        XCTAssertEqual(entity.createdAt, TestData.participant.createdAt)
        XCTAssertEqual(entity.trip?.id, TestData.trip.id)
    }

    func testToDomain_mapsAllProperties() {
        let tripEntity = TripMapper.toEntity(TestData.trip)
        let entity = ParticipantMapper.toEntity(
            TestData.participant,
            trip: tripEntity
        )
        let participant = ParticipantMapper.toDomain(entity)

        XCTAssertEqual(participant.id, TestData.participant.id)
        XCTAssertEqual(participant.name, TestData.participant.name)
        XCTAssertEqual(participant.email, TestData.participant.email)
        XCTAssertEqual(
            participant.createdAt,
            TestData.participant.createdAt
        )
    }
}
