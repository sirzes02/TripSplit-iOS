import Foundation

struct DebtSummary: Identifiable {
    let id: String
    let debt: Debt
    let debtorName: String
    let creditorName: String
    let amountCents: Int
    let currencyCode: String

    init(debt: Debt, participantNames: [UUID: String]) {
        let unknownName = String(localized: AppStrings.balancesUnknownParticipant)
        id = "\(debt.debtorId)-\(debt.creditorId)-\(debt.currencyCode)"
        self.debt = debt
        debtorName = participantNames[debt.debtorId] ?? unknownName
        creditorName = participantNames[debt.creditorId] ?? unknownName
        amountCents = debt.amountCents
        currencyCode = debt.currencyCode
    }
}
