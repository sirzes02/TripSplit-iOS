import Foundation

struct DebtSummary: Identifiable {
    let id: String
    let debtorName: String
    let creditorName: String
    let amountCents: Int
    let currencyCode: String
}
