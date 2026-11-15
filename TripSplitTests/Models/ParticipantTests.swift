//
//  ParticipantTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

@testable import TripSplit
import XCTest

final class ParticipantTests: XCTestCase {
    func testInit_setsAllProvidedValues() {
        let participant = TestData.participant

        XCTAssertEqual(participant.id, TestData.participant.id)
        XCTAssertEqual(participant.name, "Santiago")
        XCTAssertEqual(participant.email, "santiago@example.com")
        XCTAssertEqual(
            participant.createdAt,
            TestData.participant.createdAt
        )
    }

    func testInit_withoutEmail_setsEmailToNil() {
        let participant = Participant(name: "Santiago")

        XCTAssertNil(participant.email)
        XCTAssertEqual(participant.name, "Santiago")
    }

    func testInit_generatesDefaultValues() {
        let beforeCreation = Date.now

        let participant = Participant(name: "Santiago")

        let afterCreation = Date.now

        XCTAssertGreaterThanOrEqual(
            participant.createdAt,
            beforeCreation
        )

        XCTAssertLessThanOrEqual(
            participant.createdAt,
            afterCreation
        )
    }
}
