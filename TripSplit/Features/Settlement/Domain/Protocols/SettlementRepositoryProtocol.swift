import Foundation

protocol SettlementRepositoryProtocol {
    func fetchSettlements(tripId: UUID) async throws -> [Settlement]
    func saveSettlement(_ settlement: Settlement) async throws
    func deleteSettlement(id: UUID) async throws
}
