import Foundation

enum BalanceCalculator {
    // swiftlint:disable:next function_body_length
    static func makeDebts(
        expenses: [Expense],
        settlements: [Settlement],
        participants: [Participant]
    ) -> [DebtSummary] {
        struct BalanceKey: Hashable {
            let participantId: UUID
            let currencyCode: String
        }

        var balances: [BalanceKey: Int] = [:]
        let names = Dictionary(uniqueKeysWithValues: participants.map { ($0.id, $0.name) })

        for expense in expenses {
            let payerKey = BalanceKey(
                participantId: expense.paidByParticipantId,
                currencyCode: expense.currencyCode
            )
            balances[payerKey, default: 0] += expense.amountCents

            let shares: [(participantId: UUID, amountOwedCents: Int)] = if expense.shares.isEmpty {
                makeEqualShares(
                    amountCents: expense.amountCents,
                    participantIds: participants.map(\.id)
                )
            } else {
                expense.shares.map {
                    (participantId: $0.participantId, amountOwedCents: $0.amountOwedCents)
                }
            }

            for share in shares {
                let shareKey = BalanceKey(
                    participantId: share.participantId,
                    currencyCode: expense.currencyCode
                )
                balances[shareKey, default: 0] -= share.amountOwedCents
            }
        }

        for settlement in settlements {
            let fromKey = BalanceKey(
                participantId: settlement.fromParticipantId,
                currencyCode: settlement.currencyCode
            )
            let toKey = BalanceKey(
                participantId: settlement.toParticipantId,
                currencyCode: settlement.currencyCode
            )
            balances[fromKey, default: 0] += settlement.amountCents
            balances[toKey, default: 0] -= settlement.amountCents
        }

        return Set(balances.keys.map(\.currencyCode)).sorted().flatMap { currencyCode in
            var creditors = balances
                .filter { $0.key.currencyCode == currencyCode && $0.value > 0 }
                .map { ($0.key.participantId, $0.value) }
                .sorted { $0.1 > $1.1 }
            var debtors = balances
                .filter { $0.key.currencyCode == currencyCode && $0.value < 0 }
                .map { ($0.key.participantId, -$0.value) }
                .sorted { $0.1 > $1.1 }

            var result: [DebtSummary] = []
            var creditorIndex = 0
            var debtorIndex = 0

            while creditorIndex < creditors.count, debtorIndex < debtors.count {
                let amount = min(
                    creditors[creditorIndex].1,
                    debtors[debtorIndex].1
                )
                let creditorId = creditors[creditorIndex].0
                let debtorId = debtors[debtorIndex].0

                if amount > 0 {
                    result.append(
                        DebtSummary(
                            id: debtorId.uuidString + "-" + creditorId.uuidString + "-" + currencyCode,
                            debtorName: names[debtorId] ?? String(localized: AppStrings.balancesUnknownParticipant),
                            creditorName: names[creditorId] ?? String(localized: AppStrings.balancesUnknownParticipant),
                            amountCents: amount,
                            currencyCode: currencyCode
                        )
                    )
                }

                creditors[creditorIndex].1 -= amount
                debtors[debtorIndex].1 -= amount

                if creditors[creditorIndex].1 == 0 {
                    creditorIndex += 1
                }
                if debtors[debtorIndex].1 == 0 {
                    debtorIndex += 1
                }
            }

            return result
        }
    }

    private static func makeEqualShares(
        amountCents: Int,
        participantIds: [UUID]
    ) -> [(participantId: UUID, amountOwedCents: Int)] {
        guard !participantIds.isEmpty else {
            return []
        }

        let baseAmount = amountCents / participantIds.count
        let remainder = amountCents % participantIds.count

        return participantIds.enumerated().map { index, participantId in
            (
                participantId: participantId,
                amountOwedCents: baseAmount + (index < remainder ? 1 : 0)
            )
        }
    }
}
