import Foundation
import Observation

struct DebtSummary: Identifiable {
    let id: String
    let debtorName: String
    let creditorName: String
    let amountCents: Int
    let currencyCode: String
}

@MainActor
@Observable
final class BalanceViewModel {
    private let expenseRepository: any ExpenseRepositoryProtocol
    private let settlementRepository: any SettlementRepositoryProtocol
    private let participantRepository: any ParticipantRepositoryProtocol

    private(set) var debts: [DebtSummary] = []
    private(set) var isLoading = false
    var errorMessage: String?

    init(dependencies: AppDependencies) {
        expenseRepository = dependencies.expenseRepository
        settlementRepository = dependencies.settlementRepository
        participantRepository = dependencies.participantRepository
    }

    func load(tripId: UUID) async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let expenses = expenseRepository.fetchExpenses(tripId: tripId)
            async let settlements = settlementRepository.fetchSettlements(tripId: tripId)
            async let participants = participantRepository.fetchParticipants(tripId: tripId)

            let (loadedExpenses, loadedSettlements, loadedParticipants) = try await (
                expenses,
                settlements,
                participants
            )
            debts = makeDebts(
                expenses: loadedExpenses,
                settlements: loadedSettlements,
                participants: loadedParticipants
            )
        } catch is CancellationError {
            return
        } catch {
            errorMessage = String(localized: "balances.error.load")
        }
    }

    private func makeDebts(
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
                            id: "\(debtorId.uuidString)-\(creditorId.uuidString)-\(currencyCode)",
                            debtorName: names[debtorId] ?? String(localized: "balances.unknownParticipant"),
                            creditorName: names[creditorId] ?? String(localized: "balances.unknownParticipant"),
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
