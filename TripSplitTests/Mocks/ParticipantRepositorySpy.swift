import Foundation
@testable import TripSplit

@MainActor
final class ParticipantRepositorySpy: ParticipantRepositoryProtocol {
    // MARK: - Stubbed Data

    var participants: [UUID: [Participant]] = [:]

    // MARK: - Error Injection

    var fetchError: Error?
    var addError: Error?
    var updateError: Error?
    var deleteError: Error?

    // MARK: - Call Counts

    private(set) var fetchCallCount = 0
    private(set) var fetchParticipantCountsCallCount = 0
    private(set) var addCallCount = 0
    private(set) var updateCallCount = 0
    private(set) var deleteCallCount = 0

    // MARK: - ParticipantRepositoryProtocol

    func fetchParticipants(tripId: UUID) async throws -> [Participant] {
        fetchCallCount += 1

        if let fetchError {
            throw fetchError
        }

        return participants[tripId, default: []]
    }

    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int] {
        fetchParticipantCountsCallCount += 1

        if let fetchError {
            throw fetchError
        }

        return tripIds.reduce(
            into: Dictionary(uniqueKeysWithValues: tripIds.map { ($0, 0) })
        ) { counts, tripId in
            counts[tripId] = participants[tripId, default: []].count
        }
    }

    func addParticipant(
        _ participant: Participant,
        to tripId: UUID
    ) async throws {
        addCallCount += 1

        if let addError {
            throw addError
        }

        participants[tripId, default: []].append(participant)
    }

    func updateParticipant(_ participant: Participant) async throws {
        updateCallCount += 1

        if let updateError {
            throw updateError
        }

        for tripId in participants.keys {
            guard let index = participants[tripId]?.firstIndex(
                where: { $0.id == participant.id }
            ) else {
                continue
            }

            participants[tripId]?[index] = participant
            return
        }

        throw MockRepositoryError.notFound
    }

    func deleteParticipant(id: UUID) async throws {
        deleteCallCount += 1

        if let deleteError {
            throw deleteError
        }

        for tripId in participants.keys {
            guard let index = participants[tripId]?.firstIndex(
                where: { $0.id == id }
            ) else {
                continue
            }

            participants[tripId]?.remove(at: index)
            return
        }

        throw MockRepositoryError.notFound
    }
}
