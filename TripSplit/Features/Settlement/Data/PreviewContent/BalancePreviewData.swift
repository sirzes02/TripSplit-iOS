import Foundation

enum BalancePreviewData {
    static let expenseId = UUID()

    static let expense = Expense(
        id: expenseId,
        tripId: PreviewData.Trips.sanAndres.id,
        description: "Cena en la playa",
        amountCents: 120_000,
        currencyCode: "COP",
        paidByParticipantId: PreviewData.Participants.santiago.id,
        shares: [
            ExpenseShare(
                expenseId: expenseId,
                participantId: PreviewData.Participants.santiago.id,
                shareBasisPoints: 3334,
                amountOwedCents: 40000
            ),
            ExpenseShare(
                expenseId: expenseId,
                participantId: PreviewData.Participants.laura.id,
                shareBasisPoints: 3333,
                amountOwedCents: 40000
            ),
            ExpenseShare(
                expenseId: expenseId,
                participantId: PreviewData.Participants.andres.id,
                shareBasisPoints: 3333,
                amountOwedCents: 40000
            ),
        ]
    )

    static func dependencies(expenses: [Expense]) -> AppDependencies {
        AppDependencies(
            tripRepository: MockTripRepository(),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.all,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(expenses: expenses),
            settlementRepository: MockSettlementRepository()
        )
    }
}
