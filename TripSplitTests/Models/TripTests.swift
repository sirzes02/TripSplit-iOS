//
//  TripTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

@testable import TripSplit
import XCTest

final class TripTests: XCTestCase {
    func testInit_setsAllProvidedValues() {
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

        XCTAssertEqual(trip.id, id)
        XCTAssertEqual(trip.name, "Vacation")
        XCTAssertEqual(trip.destination, "Cartagena")
        XCTAssertEqual(trip.startDate, startDate)
        XCTAssertEqual(trip.endDate, endDate)
        XCTAssertEqual(trip.createdAt, createdAt)
    }

    func testInit_generatesDefaultValues() {
        let beforeCreation = Date.now
        let trip = Trip(
            name: "Vacation",
            destination: "Cartagena",
            startDate: Date.now,
            endDate: Date.now
        )
        let afterCreation = Date.now

        XCTAssertNotEqual(trip.id, UUID())
        XCTAssertGreaterThanOrEqual(
            trip.createdAt,
            beforeCreation
        )
        XCTAssertLessThanOrEqual(
            trip.createdAt,
            afterCreation
        )
    }
}
