//
//  TripTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("Trip")
struct TripTests {
    @Test("Init Sets All Provided Values")
    func init_setsAllProvidedValues() {
        let id = UUID()
        let startDate = Date.now
        let endDate = startDate.addingTimeInterval(86400)
        let createdAt = Date.now
        let trip = Trip(
            id: id,
            name: "Vacation",
            destination: "Cartagena",
            startDate: startDate,
            endDate: endDate,
            createdAt: createdAt
        )

        #expect(trip.id == id)
        #expect(trip.name == "Vacation")
        #expect(trip.destination == "Cartagena")
        #expect(trip.startDate == startDate)
        #expect(trip.endDate == endDate)
        #expect(trip.createdAt == createdAt)
    }

    @Test("Init Generates Default Values")
    func init_generatesDefaultValues() {
        let beforeCreation = Date.now
        let trip = Trip(
            name: "Vacation",
            destination: "Cartagena",
            startDate: Date.now,
            endDate: Date.now
        )
        let afterCreation = Date.now

        #expect(trip.id != UUID())
        #expect(trip.createdAt >= beforeCreation)
        #expect(trip.createdAt <= afterCreation)
    }
}
