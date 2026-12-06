//
//  ExpenseMapperTests.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ExpenseMapper")
struct ExpenseMapperTests {
    @Test("ToEntity maps Expense And Shares")
    func toEntity_mapsExpenseAndShares() {
        let (trip, participants) = makeTripWithParticipants()
        let entity = ExpenseMapper.toEntity(
            TestData.expense,
            trip: trip,
            paidBy: participants[0]
        )

        #expect(entity.id == TestData.expense.id)
        #expect(entity.trip?.id == TestData.trip.id)
        #expect(entity.paidBy?.id == TestData.participant.id)
        #expect(entity.descriptionText == TestData.expense.description)
        #expect(entity.amountCents == TestData.expense.amountCents)
        #expect(entity.shares.count == 2)
        let participantIds = Set(entity.shares.compactMap(\.participant?.id))
        let expectedParticipantIds = Set([TestData.participant.id, TestData.anotherParticipant.id])
        #expect(participantIds == expectedParticipantIds)
    }

    @Test("ToDomain maps Expense And Shares")
    func toDomain_mapsExpenseAndShares() throws {
        let (trip, participants) = makeTripWithParticipants()
        let entity = ExpenseMapper.toEntity(TestData.expense, trip: trip, paidBy: participants[0])

        let mapped = try #require(ExpenseMapper.toDomain(entity))

        #expect(mapped.id == TestData.expense.id)
        #expect(mapped.tripId == TestData.expense.tripId)
        #expect(mapped.description == TestData.expense.description)
        #expect(mapped.amountCents == TestData.expense.amountCents)
        #expect(mapped.currencyCode == TestData.expense.currencyCode)
        #expect(mapped.paidByParticipantId == TestData.expense.paidByParticipantId)
        #expect(mapped.shares.count == 2)
        #expect(Set(mapped.shares.map(\.id)) == Set(TestData.expense.shares.map(\.id)))
    }

    @Test("ToDomain returns Nil When Required Relationships Are Missing")
    func toDomain_returnsNilWhenRequiredRelationshipsAreMissing() {
        let entity = ExpenseEntity(
            descriptionText: "Orphan expense",
            amountCents: 500,
            currencyCode: "COP",
            occurredAt: .now,
            createdAt: .now
        )

        #expect(ExpenseMapper.toDomain(entity) == nil)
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
@Suite("ExpenseShareMapper")
struct ExpenseShareMapperTests {
    @Test("ToDomain maps Share")
    func toDomain_mapsShare() throws {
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

        let mapped = try #require(ExpenseShareMapper.toDomain(entity))

        #expect(mapped.id == TestData.expenseShare.id)
        #expect(mapped.expenseId == TestData.expenseShare.expenseId)
        #expect(mapped.participantId == TestData.expenseShare.participantId)
        #expect(mapped.shareBasisPoints == 5000)
        #expect(mapped.amountOwedCents == 6000)
    }

    @Test("ToDomain returns Nil When Relationships Are Missing")
    func toDomain_returnsNilWhenRelationshipsAreMissing() {
        let entity = ExpenseShareEntity(shareBasisPoints: 5000, amountOwedCents: 6000)

        #expect(ExpenseShareMapper.toDomain(entity) == nil)
    }
}
