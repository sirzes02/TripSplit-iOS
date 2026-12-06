//
//  TripMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import TripSplit

@MainActor
@Suite("TripMapper")
struct TripMapperTests {
    @Test("To Entity Maps All Properties")
    func toEntity_mapsAllProperties() {
        let trip = TestData.trip

        let entity = TripMapper.toEntity(trip)

        #expect(entity.id == trip.id)
        #expect(entity.name == trip.name)
        #expect(entity.destination == trip.destination)
        #expect(entity.startDate == trip.startDate)
        #expect(entity.endDate == trip.endDate)
        #expect(entity.createdAt == trip.createdAt)
    }

    @MainActor
    @Test("To Domain Maps All Properties")
    func toDomain_mapsAllProperties() {
        let trip = TestData.trip

        let entity = TripMapper.toEntity(trip)
        let mappedTrip = TripMapper.toDomain(entity)

        #expect(mappedTrip.id == trip.id)
        #expect(mappedTrip.name == trip.name)
        #expect(mappedTrip.destination == trip.destination)
        #expect(mappedTrip.startDate == trip.startDate)
        #expect(mappedTrip.endDate == trip.endDate)
        #expect(mappedTrip.createdAt == trip.createdAt)
    }
}
