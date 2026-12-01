//
//  ExpenseMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import SwiftData
@testable import TripSplit
import XCTest

@MainActor
final class ExpenseMapperTests: XCTestCase {
    func testToEntity_mapsExpenseAndShares() {
        let (trip, participants) = makeTripWithParticipants()
        let entity = ExpenseMapper.toEntity(
            TestData.expense,
            trip: trip,
            paidBy: participants[0]
        )

        XCTAssertEqual(entity.id, TestData.expense.id)
        XCTAssertEqual(entity.trip?.id, TestData.trip.id)
        XCTAssertEqual(entity.paidBy?.id, TestData.participant.id)
        XCTAssertEqual(entity.descriptionText, TestData.expense.description)
        XCTAssertEqual(entity.amountCents, TestData.expense.amountCents)
        XCTAssertEqual(entity.shares.count, 2)
        let participantIds = Set(entity.shares.compactMap(\.participant?.id))
        let expectedParticipantIds = Set([TestData.participant.id, TestData.anotherParticipant.id])
        XCTAssertEqual(participantIds, expectedParticipantIds)
    }

    func testToDomain_mapsExpenseAndShares() throws {
        let (trip, participants) = makeTripWithParticipants()
        let entity = ExpenseMapper.toEntity(TestData.expense, trip: trip, paidBy: participants[0])

        let mapped = try XCTUnwrap(ExpenseMapper.toDomain(entity))

        XCTAssertEqual(mapped.id, TestData.expense.id)
        XCTAssertEqual(mapped.tripId, TestData.expense.tripId)
        XCTAssertEqual(mapped.description, TestData.expense.description)
        XCTAssertEqual(mapped.amountCents, TestData.expense.amountCents)
        XCTAssertEqual(mapped.currencyCode, TestData.expense.currencyCode)
        XCTAssertEqual(mapped.paidByParticipantId, TestData.expense.paidByParticipantId)
        XCTAssertEqual(mapped.shares.count, 2)
        XCTAssertEqual(Set(mapped.shares.map(\.id)), Set(TestData.expense.shares.map(\.id)))
    }

    func testToDomain_returnsNilWhenRequiredRelationshipsAreMissing() {
        let entity = ExpenseEntity(
            descriptionText: "Orphan expense",
            amountCents: 500,
            currencyCode: "COP",
            occurredAt: .now,
            createdAt: .now
        )

        XCTAssertNil(ExpenseMapper.toDomain(entity))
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

@MainActor
final class ExpenseShareMapperTests: XCTestCase {
    func testToDomain_mapsShare() throws {
        let trip = TripMapper.toEntity(TestData.trip)
        let participant = ParticipantMapper.toEntity(TestData.participant, trip: trip)
        let expense = ExpenseEntity(
            id: TestData.expense.id,
            descriptionText: "Dinner",
            amountCents: 12000,
            currencyCode: "COP",
            occurredAt: .now,
            createdAt: .now,
            trip: trip,
            paidBy: participant
        )
        let entity = ExpenseShareMapper.toEntity(
            TestData.expenseShare,
            expense: expense,
            participant: participant
        )

        let mapped = try XCTUnwrap(ExpenseShareMapper.toDomain(entity))

        XCTAssertEqual(mapped.id, TestData.expenseShare.id)
        XCTAssertEqual(mapped.expenseId, TestData.expenseShare.expenseId)
        XCTAssertEqual(mapped.participantId, TestData.expenseShare.participantId)
        XCTAssertEqual(mapped.shareBasisPoints, 5000)
        XCTAssertEqual(mapped.amountOwedCents, 6000)
    }

    func testToDomain_returnsNilWhenRelationshipsAreMissing() {
        let entity = ExpenseShareEntity(shareBasisPoints: 5000, amountOwedCents: 6000)

        XCTAssertNil(ExpenseShareMapper.toDomain(entity))
    }
}
