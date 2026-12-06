//
//  TestData.swift
//  TripSplitTests
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
@testable import TripSplit

@MainActor
enum TestData {
    // MARK: - Trips

    static let trip = Trip(
        id: makeUUID("AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA"),
        name: "Vacation",
        destination: "Cartagena",
        startDate: Date(timeIntervalSince1970: 1_800_000_000),
        endDate: Date(timeIntervalSince1970: 1_800_259_200),
        createdAt: Date(timeIntervalSince1970: 1_799_000_000)
    )

    static let anotherTrip = Trip(
        id: makeUUID("BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB"),
        name: "Weekend",
        destination: "Medellín",
        startDate: Date(timeIntervalSince1970: 1_810_000_000),
        endDate: Date(timeIntervalSince1970: 1_810_259_200),
        createdAt: Date(timeIntervalSince1970: 1_809_000_000)
    )

    // MARK: - Participants

    static let participant = Participant(
        id: makeUUID("CCCCCCCC-CCCC-CCCC-CCCC-CCCCCCCCCCCC"),
        name: "Santiago",
        email: "santiago@example.com",
        createdAt: Date(timeIntervalSince1970: 1_799_100_000)
    )

    static let anotherParticipant = Participant(
        id: makeUUID("DDDDDDDD-DDDD-DDDD-DDDD-DDDDDDDDDDDD"),
        name: "Laura",
        email: "laura@example.com",
        createdAt: Date(timeIntervalSince1970: 1_799_200_000)
    )

    // MARK: - Expenses

    static let expense = Expense(
        id: makeUUID("EEEEEEEE-EEEE-EEEE-EEEE-EEEEEEEEEEEE"),
        tripId: trip.id,
        description: "Dinner",
        amountCents: 12000,
        currencyCode: "COP",
        paidByParticipantId: participant.id,
        occurredAt: Date(timeIntervalSince1970: 1_800_100_000),
        createdAt: Date(timeIntervalSince1970: 1_800_100_100),
        shares: [expenseShare, anotherExpenseShare]
    )

    static let expenseShare = ExpenseShare(
        id: makeUUID("FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF"),
        expenseId: makeUUID("EEEEEEEE-EEEE-EEEE-EEEE-EEEEEEEEEEEE"),
        participantId: participant.id,
        shareBasisPoints: 5000,
        amountOwedCents: 6000
    )

    static let anotherExpenseShare = ExpenseShare(
        id: makeUUID("11111111-1111-1111-1111-111111111111"),
        expenseId: makeUUID("EEEEEEEE-EEEE-EEEE-EEEE-EEEEEEEEEEEE"),
        participantId: anotherParticipant.id,
        shareBasisPoints: 5000,
        amountOwedCents: 6000
    )

    // MARK: - Settlements

    static let settlement = Settlement(
        id: makeUUID("22222222-2222-2222-2222-222222222222"),
        tripId: trip.id,
        fromParticipantId: participant.id,
        toParticipantId: anotherParticipant.id,
        amountCents: 6000,
        currencyCode: "COP",
        paidAt: Date(timeIntervalSince1970: 1_800_200_000),
        note: "Dinner reimbursement"
    )

    private static func makeUUID(_ value: String) -> UUID {
        guard let uuid = UUID(uuidString: value) else {
            fatalError("Invalid test UUID: \(value)")
        }

        return uuid
    }
}
