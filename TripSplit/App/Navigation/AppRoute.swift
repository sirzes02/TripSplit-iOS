import Foundation

enum AppRoute: Hashable {
    case tripDetail(Trip)
    case participants(tripId: UUID)
    case expenses(tripId: UUID)
    case balances(tripId: UUID)
}
