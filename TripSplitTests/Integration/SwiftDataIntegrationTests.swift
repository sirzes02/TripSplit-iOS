import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("SwiftDataIntegration")
struct SwiftDataIntegrationTests {
    @Test("Trip Expense And Balance Flow Uses SwiftData Repositories")
    func tripExpenseAndBalanceFlowUsesSwiftDataRepositories() async throws {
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

        try await dependencies.tripUseCase.saveTrip(trip)
        try await dependencies.participantUseCase.addParticipant(payer, to: trip.id)
        try await dependencies.participantUseCase.addParticipant(debtor, to: trip.id)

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
                )
            ]
        )

        try await dependencies.expenseUseCase.saveExpense(expense, receiptData: nil)

        let loadedTrips = try await dependencies.tripUseCase.fetchTrips()
        let loadedParticipants = try await dependencies.participantUseCase.fetchParticipants(tripId: trip.id)
        let loadedExpenses = try await dependencies.expenseUseCase.fetchExpenses(tripId: trip.id)
        let debts = try await dependencies.balanceUseCase.calculateBalances(for: trip.id)

        #expect(loadedTrips.map(\.id) == [trip.id])
        #expect(loadedParticipants.count == 2)
        #expect(loadedExpenses.count == 1)
        #expect(debts.count == 1)
        #expect(debts.first?.debtorId == debtor.id)
        #expect(debts.first?.creditorId == payer.id)
        #expect(debts.first?.amountCents == 5000)
    }

    @Test("Deleting Trip Removes Its Participants And Expenses")
    func deletingTripRemovesItsParticipantsAndExpenses() async throws {
        let container = try DependencyContainer(environment: .testing)
        let dependencies = container.appDependencies
        let trip = Trip(
            name: "Trip to delete",
            destination: "Medellín",
            startDate: .now,
            endDate: .now.addingTimeInterval(86400)
        )
        let participant = Participant(name: "Participant")

        try await dependencies.tripUseCase.saveTrip(trip)
        try await dependencies.participantUseCase.addParticipant(participant, to: trip.id)
        try await dependencies.tripUseCase.deleteTrip(id: trip.id)

        let remainingTrips = try await dependencies.tripUseCase.fetchTrips()
        let remainingParticipants = try await dependencies.participantUseCase.fetchParticipants(tripId: trip.id)
        let remainingExpenses = try await dependencies.expenseUseCase.fetchExpenses(tripId: trip.id)

        #expect(remainingTrips.isEmpty)
        #expect(remainingParticipants.isEmpty)
        #expect(remainingExpenses.isEmpty)
    }
}
