//
//  LocalTripRepository.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation
import SwiftData

@MainActor
final class LocalTripRepository: TripRepositoryProtocol {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func fetchTrips() async throws -> [Trip] {
        let descriptor = FetchDescriptor<TripEntity>(
            sortBy: [
                SortDescriptor(\.createdAt, order: .reverse)
            ]
        )
        let entities = try context.fetch(descriptor)
        
        return entities.map { TripMapper.toDomain($0) }
    }
    
    func saveTrip(_ trip: Trip) async throws {
        let descriptor = FetchDescriptor<TripEntity>()
        let entities = try context.fetch(descriptor)
        
        if let existing = entities.first(where: {$0.id == trip.id}) {
            existing.name = trip.name
            existing.destination = trip.destination
            existing.startDate = trip.startDate
            existing.endDate = trip.endDate
        } else {
            let entity = TripMapper.toEntity(trip)
            context.insert(entity)
        }
        
        try context.save()
    }
    
    func deleteTrip(id: UUID) async throws {
        let descriptor = FetchDescriptor<TripEntity>()
        let entities = try context.fetch(descriptor)
        
        guard let entity = entities.first(where: { $0.id == id }) else {
            throw RepositoryError.notFound
        }
        
        context.delete(entity)
        try context.save()
    }
}
