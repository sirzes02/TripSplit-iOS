import Foundation

struct Debt: Hashable {
    let debtorId: UUID
    let creditorId: UUID
    let amountCents: Int
    let currencyCode: String
}
