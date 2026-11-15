//
//  ParticipantMapper.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

enum ParticipantMapper {
    static func toDomain(
        _ entity: ParticipantEntity
    ) -> Participant {
        Participant(
            id: entity.id,
            name: entity.name,
            email: entity.email,
            createdAt: entity.createdAt
        )
    }

    static func toEntity(
        _ participant: Participant,
        trip: TripEntity
    ) -> ParticipantEntity {
        ParticipantEntity(
            id: participant.id,
            name: participant.name,
            email: participant.email,
            createdAt: participant.createdAt,
            trip: trip
        )
    }
}
