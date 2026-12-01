//
//  ExpenseShareMapper.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

@MainActor
enum ExpenseShareMapper {
    static func toDomain(_ entity: ExpenseShareEntity) -> ExpenseShare? {
        guard
            let expenseId = entity.expense?.id,
            let participantId = entity.participant?.id
                else {
            return nil
        }
        
        return ExpenseShare(
            id: entity.id,
            expenseId: expenseId,
            participantId: participantId,
            shareBasisPoints: entity.shareBasisPoints,
            amountOwedCents: entity.amountOwedCents
        )
    }
    
    static func toEntity(
        _ share: ExpenseShare,
        expense: ExpenseEntity,
        participant: ParticipantEntity?
    ) -> ExpenseShareEntity {
        ExpenseShareEntity(
            id: share.id,
            shareBasisPoints: share.shareBasisPoints,
            amountOwedCents: share.amountOwedCents,
            expense: expense,
            participant: participant
        )
    }
}
