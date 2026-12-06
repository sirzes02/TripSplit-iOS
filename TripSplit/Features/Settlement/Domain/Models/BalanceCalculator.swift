import Foundation

enum BalanceCalculator {
    // swiftlint:disable:next function_body_length
    static func makeDebts(expenses: [Expense], settlements: [Settlement]) -> [Debt] {
        struct BalanceKey: Hashable {
            let participantId: UUID
            let currencyCode: String
        }

        var balances: [BalanceKey: Int] = [:]

        // Expenses without shares are not split, so they do not affect balances.
        for expense in expenses where !expense.shares.isEmpty {
            let payerKey = BalanceKey(
                participantId: expense.paidByParticipantId,
                currencyCode: expense.currencyCode
            )
            balances[payerKey, default: 0] += expense.amountCents

            for share in expense.shares {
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

            var result: [Debt] = []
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
                        Debt(
                            debtorId: debtorId,
                            creditorId: creditorId,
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
}
