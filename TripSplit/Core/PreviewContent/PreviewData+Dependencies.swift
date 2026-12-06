import Foundation

extension PreviewData {
    /// Builds in-memory dependencies for SwiftUI previews.
    /// Participants are attached to `Trips.sanAndres`.
    static func dependencies(
        trips: [Trip] = Trips.all,
        participants: [Participant] = Participants.all,
        expenses: [Expense] = [],
        settlements: [Settlement] = []
    ) -> AppDependencies {
        AppDependencies(
            tripRepository: MockTripRepository(trips: trips),
            participantRepository: MockParticipantRepository(
                participants: participants,
                tripId: Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(expenses: expenses),
            settlementRepository: MockSettlementRepository(settlements: settlements)
        )
    }
}
