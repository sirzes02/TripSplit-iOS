import Foundation

@MainActor
protocol ParticipantUseCaseProtocol {
    func fetchParticipants(tripId: UUID) async throws -> [Participant]
    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int]
    func addParticipant(_ participant: Participant, to tripId: UUID) async throws
    func updateParticipant(_ participant: Participant) async throws
    func deleteParticipant(id: UUID) async throws
}

@MainActor
final class DefaultParticipantUseCase: ParticipantUseCaseProtocol {
    private let repository: any ParticipantRepositoryProtocol

    init(repository: any ParticipantRepositoryProtocol) {
        self.repository = repository
    }

    func fetchParticipants(tripId: UUID) async throws -> [Participant] {
        try await repository.fetchParticipants(tripId: tripId)
    }

    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int] {
        try await repository.fetchParticipantCounts(for: tripIds)
    }

    func addParticipant(_ participant: Participant, to tripId: UUID) async throws {
        try await repository.addParticipant(participant, to: tripId)
    }

    func updateParticipant(_ participant: Participant) async throws {
        try await repository.updateParticipant(participant)
    }

    func deleteParticipant(id: UUID) async throws {
        try await repository.deleteParticipant(id: id)
    }
}
