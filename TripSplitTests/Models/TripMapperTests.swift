//
//  TripMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

final class TripMapperTests: XCTestCase {
    func testToEntity_mapsAllProperties() {
        let trip = TestData.trip

        let entity = TripMapper.toEntity(trip)

        XCTAssertEqual(entity.id, trip.id)
        XCTAssertEqual(entity.name, trip.name)
        XCTAssertEqual(entity.destination, trip.destination)
        XCTAssertEqual(entity.startDate, trip.startDate)
        XCTAssertEqual(entity.endDate, trip.endDate)
        XCTAssertEqual(entity.createdAt, trip.createdAt)
    }

    @MainActor
    func testToDomain_mapsAllProperties() {
        let trip = TestData.trip

        let entity = TripMapper.toEntity(trip)
        let mappedTrip = TripMapper.toDomain(entity)

        XCTAssertEqual(mappedTrip.id, trip.id)
        XCTAssertEqual(mappedTrip.name, trip.name)
        XCTAssertEqual(mappedTrip.destination, trip.destination)
        XCTAssertEqual(mappedTrip.startDate, trip.startDate)
        XCTAssertEqual(mappedTrip.endDate, trip.endDate)
        XCTAssertEqual(mappedTrip.createdAt, trip.createdAt)
    }
}
