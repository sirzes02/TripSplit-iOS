//
//  TripEntity+Mapping.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

extension TripEntity {
    convenience init(from trip: Trip) {
        self.init(
            id: trip.id,
            name: trip.name,
            destination: trip.destination,
            startDate: trip.startDate,
            endDate: trip.endDate,
            createdAt: trip.createdAt
        )
    }
    
    func toDomain() -> Trip {
        Trip(
            id: id,
            name: name,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            createdAt: createdAt
        )
    }
}
