@testable import TripSplit
import XCTest

@MainActor
final class SwiftDataIntegrationTests: XCTestCase {
    func testTripExpenseAndBalanceFlowUsesSwiftDataRepositories() async throws {
        let container = try DependencyContainer(environment: .testing)
        let dependencies = container.appDependencies
        let trip = Trip(
            name: "Integration trip",
            destination: "Bogotá",
            startDate: .now,
            endDate: .now.addingTimeInterval(86400)
        )
        let payer = Participant(name: "Payer")
        let debtor = Participant(name: "Debtor")

        try await dependencies.tripRepository.saveTrip(trip)
        try await dependencies.participantRepository.addParticipant(payer, to: trip.id)
        try await dependencies.participantRepository.addParticipant(debtor, to: trip.id)

        let expense = Expense(
            tripId: trip.id,
            description: "Dinner",
            amountCents: 10000,
            currencyCode: "COP",
            paidByParticipantId: payer.id,
            shares: [
                ExpenseShare(
                    expenseId: UUID(),
                    participantId: payer.id,
                    shareBasisPoints: 5000,
                    amountOwedCents: 5000
                ),
                ExpenseShare(
                    expenseId: UUID(),
                    participantId: debtor.id,
                    shareBasisPoints: 5000,
                    amountOwedCents: 5000
                ),
            ]
        )

        try await dependencies.expenseRepository.saveExpense(expense, receiptData: nil)

        let loadedTrips = try await dependencies.tripRepository.fetchTrips()
        let loadedParticipants = try await dependencies.participantRepository.fetchParticipants(tripId: trip.id)
        let loadedExpenses = try await dependencies.expenseRepository.fetchExpenses(tripId: trip.id)
        let debts = try await dependencies.balanceUseCase.calculateBalances(for: trip.id)

        XCTAssertEqual(loadedTrips.map(\.id), [trip.id])
        XCTAssertEqual(loadedParticipants.count, 2)
        XCTAssertEqual(loadedExpenses.count, 1)
        XCTAssertEqual(debts.count, 1)
        XCTAssertEqual(debts.first?.debtorName, debtor.name)
        XCTAssertEqual(debts.first?.creditorName, payer.name)
        XCTAssertEqual(debts.first?.amountCents, 5000)
    }

    func testDeletingTripRemovesItsParticipantsAndExpenses() async throws {
        let container = try DependencyContainer(environment: .testing)
        let dependencies = container.appDependencies
        let trip = Trip(
            name: "Trip to delete",
            destination: "Medellín",
            startDate: .now,
            endDate: .now.addingTimeInterval(86400)
        )
        let participant = Participant(name: "Participant")

        try await dependencies.tripRepository.saveTrip(trip)
        try await dependencies.participantRepository.addParticipant(participant, to: trip.id)
        try await dependencies.tripRepository.deleteTrip(id: trip.id)

        let remainingTrips = try await dependencies.tripRepository.fetchTrips()
        let remainingParticipants = try await dependencies.participantRepository.fetchParticipants(tripId: trip.id)
        let remainingExpenses = try await dependencies.expenseRepository.fetchExpenses(tripId: trip.id)

        XCTAssertTrue(remainingTrips.isEmpty)
        XCTAssertTrue(remainingParticipants.isEmpty)
        XCTAssertTrue(remainingExpenses.isEmpty)
    }
}
