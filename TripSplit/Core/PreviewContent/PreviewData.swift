import Foundation

enum PreviewData {
    // MARK: - Trips

    enum Trips {
        static let sanAndres = Trip(
            name: "Vacaciones",
            destination: "San Andrés",
            startDate: date(2026, 11, 15),
            endDate: date(2026, 11, 20),
            createdAt: .now
        )

        static let bogota = Trip(
            name: "Fin de semana",
            destination: "Bogotá",
            startDate: date(2026, 12, 5),
            endDate: date(2026, 12, 8),
            createdAt: .now
        )

        static let medellin = Trip(
            name: "Viaje familiar",
            destination: "Medellín",
            startDate: date(2027, 1, 10),
            endDate: date(2027, 1, 15),
            createdAt: .now
        )

        static let europe = Trip(
            name: "Europa",
            destination: "Madrid",
            startDate: date(2027, 6, 1),
            endDate: date(2027, 6, 20),
            createdAt: .now
        )

        static let all: [Trip] = [
            sanAndres,
            bogota,
            medellin,
            europe
        ]

        static let empty: [Trip] = []
        static let single: [Trip] = [sanAndres]
    }

    // MARK: - Participants

    enum Participants {
        static let santiago = Participant(
            name: "Santiago",
            email: "santiago@example.com"
        )

        static let laura = Participant(
            name: "Laura",
            email: "laura@example.com"
        )

        static let andres = Participant(
            name: "Andrés",
            email: "andres@example.com"
        )

        static let all: [Participant] = [
            santiago,
            laura,
            andres
        ]

        static let empty: [Participant] = []
        static let single: [Participant] = [santiago]
    }

    // MARK: - Expenses

    enum Expenses {
        static let beachDinnerId = UUID()

        /// Paid by Santiago and split almost equally between three participants.
        static let beachDinner = Expense(
            id: beachDinnerId,
            tripId: Trips.sanAndres.id,
            description: "Cena en la playa",
            amountCents: 120_000,
            currencyCode: "COP",
            paidByParticipantId: Participants.santiago.id,
            shares: [
                ExpenseShare(
                    expenseId: beachDinnerId,
                    participantId: Participants.santiago.id,
                    shareBasisPoints: 3334,
                    amountOwedCents: 40000
                ),
                ExpenseShare(
                    expenseId: beachDinnerId,
                    participantId: Participants.laura.id,
                    shareBasisPoints: 3333,
                    amountOwedCents: 40000
                ),
                ExpenseShare(
                    expenseId: beachDinnerId,
                    participantId: Participants.andres.id,
                    shareBasisPoints: 3333,
                    amountOwedCents: 40000
                )
            ]
        )

        static let all: [Expense] = [beachDinner]
        static let empty: [Expense] = []
    }

    // MARK: - Date Helpers

    private static func date(
        _ year: Int,
        _ month: Int,
        _ day: Int
    ) -> Date {
        Calendar.current.date(
            from: DateComponents(
                year: year,
                month: month,
                day: day
            )
        ) ?? .now
    }
}
