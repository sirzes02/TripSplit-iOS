//
//  SettlementMapper.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

enum SettlementMapper {
    static func toDomain(_ entity: SettlementEntity) -> Settlement? {
        guard
            let tripId = entity.trip?.id,
            let fromParticipantId = entity.fromParticipant?.id,
            let toParticipantId = entity.toParticipant?.id
        else {
            return nil
        }

        return Settlement(
            id: entity.id,
            tripId: tripId,
            fromParticipantId: fromParticipantId,
            toParticipantId: toParticipantId,
            amountCents: entity.amountCents,
            currencyCode: entity.currencyCode,
            paidAt: entity.paidAt,
            note: entity.note
        )
    }

    static func toEntity(
        _ settlement: Settlement,
        trip: TripEntity,
        fromParticipant: ParticipantEntity,
        toParticipant: ParticipantEntity
    ) -> SettlementEntity {
        SettlementEntity(
            id: settlement.id,
            amountCents: settlement.amountCents,
            currencyCode: settlement.currencyCode,
            paidAt: settlement.paidAt,
            note: settlement.note,
            trip: trip,
            fromParticipant: fromParticipant,
            toParticipant: toParticipant
        )
    }
}
