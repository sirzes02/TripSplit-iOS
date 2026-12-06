import Foundation

protocol BalanceUseCaseProtocol {
    func calculateBalances(for tripId: UUID) async throws -> [Debt]
}
