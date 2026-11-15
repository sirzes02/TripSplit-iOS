import Foundation
@testable import TripSplit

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

    private static func makeUUID(_ value: String) -> UUID {
        guard let uuid = UUID(uuidString: value) else {
            fatalError("Invalid test UUID: \(value)")
        }

        return uuid
    }
}
