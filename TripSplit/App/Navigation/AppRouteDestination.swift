import SwiftUI

/// Single place that maps a route to its screen.
struct AppRouteDestination: View {
    let route: AppRoute
    let dependencies: AppDependencies

    var body: some View {
        switch route {
        case let .tripDetail(trip):
            TripDetailView(trip: trip, dependencies: dependencies)
        case let .participants(tripId):
            ParticipantListView(tripId: tripId, dependencies: dependencies)
        case let .expenses(tripId):
            ExpenseListView(tripId: tripId, dependencies: dependencies)
        case let .balances(tripId):
            BalanceView(tripId: tripId, dependencies: dependencies)
        }
    }
}
