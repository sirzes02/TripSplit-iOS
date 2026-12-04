import Foundation

@MainActor
protocol SettlementUseCaseProtocol {
    func fetchSettlements(tripId: UUID) async throws -> [Settlement]
    func saveSettlement(_ settlement: Settlement) async throws
    func deleteSettlement(id: UUID) async throws
}

@MainActor
final class DefaultSettlementUseCase: SettlementUseCaseProtocol {
    private let repository: any SettlementRepositoryProtocol

    init(repository: any SettlementRepositoryProtocol) {
        self.repository = repository
    }

    func fetchSettlements(tripId: UUID) async throws -> [Settlement] {
        try await repository.fetchSettlements(tripId: tripId)
    }

    func saveSettlement(_ settlement: Settlement) async throws {
        try await repository.saveSettlement(settlement)
    }

    func deleteSettlement(id: UUID) async throws {
        try await repository.deleteSettlement(id: id)
    }
}
