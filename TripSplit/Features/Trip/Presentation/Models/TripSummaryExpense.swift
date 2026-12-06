import Foundation

struct TripSummaryExpense: Identifiable {
    let id: UUID
    let description: String
    let amountCents: Int
    let currencyCode: String
    let payerName: String
    let occurredAt: Date
}
