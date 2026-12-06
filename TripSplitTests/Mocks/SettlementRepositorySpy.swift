import Foundation
@testable import TripSplit

@MainActor
final class SettlementRepositorySpy: SettlementRepositoryProtocol {
    // MARK: - Stubbed Data

    var settlements: [Settlement] = []

    // MARK: - Error Injection

    var fetchError: Error?
    var saveError: Error?
    var deleteError: Error?

    // MARK: - Call Counts

    private(set) var fetchCallCount = 0
    private(set) var saveCallCount = 0
    private(set) var deleteCallCount = 0

    // MARK: - SettlementRepositoryProtocol

    func fetchSettlements(tripId: UUID) async throws -> [Settlement] {
        fetchCallCount += 1

        if let fetchError {
            throw fetchError
        }

        return settlements.filter { $0.tripId == tripId }
    }

    func saveSettlement(_ settlement: Settlement) async throws {
        saveCallCount += 1

        if let saveError {
            throw saveError
        }

        if let index = settlements.firstIndex(where: { $0.id == settlement.id }) {
            settlements[index] = settlement
        } else {
            settlements.append(settlement)
        }
    }

    func deleteSettlement(id: UUID) async throws {
        deleteCallCount += 1

        if let deleteError {
            throw deleteError
        }

        guard let index = settlements.firstIndex(where: { $0.id == id }) else {
            throw MockRepositoryError.notFound
        }

        settlements.remove(at: index)
    }
}
