import Foundation

@MainActor
final class MockSettlementRepository: SettlementRepositoryProtocol {
    private var settlements: [Settlement]

    init(settlements: [Settlement] = []) {
        self.settlements = settlements
    }

    func fetchSettlements(tripId: UUID) async throws -> [Settlement] {
        settlements.filter { $0.tripId == tripId }
    }

    func saveSettlement(_ settlement: Settlement) async throws {
        if let index = settlements.firstIndex(where: { $0.id == settlement.id }) {
            settlements[index] = settlement
        } else {
            settlements.append(settlement)
        }
    }

    func deleteSettlement(id: UUID) async throws {
        settlements.removeAll { $0.id == id }
    }
}
