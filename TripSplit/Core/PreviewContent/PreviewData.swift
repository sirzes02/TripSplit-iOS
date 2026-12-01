//
//  PreviewData.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

enum PreviewData {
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
            europe,
        ]

        static let empty: [Trip] = []
        static let single: [Trip] = [sanAndres]
    }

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
            andres,
        ]

        static let empty: [Participant] = []
        static let single: [Participant] = [santiago]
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
