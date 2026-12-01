//
//  SettlementRepositoryProtocol.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

@MainActor
protocol SettlementRepositoryProtocol {
    func fetchSettlements(tripId: UUID) async throws -> [Settlement]
    func saveSettlement(_ settlement: Settlement) async throws
    func deleteSettlement(id: UUID) async throws
}
