//
//  ParticipantTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("Participant")
struct ParticipantTests {
    @Test("Init Sets All Provided Values")
    func init_setsAllProvidedValues() {
        let participant = TestData.participant

        #expect(participant.id == TestData.participant.id)
        #expect(participant.name == "Santiago")
        #expect(participant.email == "santiago@example.com")
        #expect(participant.createdAt == TestData.participant.createdAt)
    }

    @Test("Init Without Email Sets Email To Nil")
    func init_withoutEmail_setsEmailToNil() {
        let participant = Participant(name: "Santiago")

        #expect(participant.email == nil)
        #expect(participant.name == "Santiago")
    }

    @Test("Init Generates Default Values")
    func init_generatesDefaultValues() {
        let beforeCreation = Date.now

        let participant = Participant(name: "Santiago")

        let afterCreation = Date.now

        #expect(participant.createdAt >= beforeCreation)

        #expect(participant.createdAt <= afterCreation)
    }
}
