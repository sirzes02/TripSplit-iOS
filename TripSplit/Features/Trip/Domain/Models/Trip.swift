import Foundation

struct Trip: Identifiable, Hashable {
    var id: UUID
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        destination: String,
        startDate: Date,
        endDate: Date,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = createdAt
    }
}
