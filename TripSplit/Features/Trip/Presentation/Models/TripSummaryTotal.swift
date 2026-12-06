import Foundation

struct TripSummaryTotal: Identifiable {
    let currencyCode: String
    let amountCents: Int

    var id: String {
        currencyCode
    }
}
