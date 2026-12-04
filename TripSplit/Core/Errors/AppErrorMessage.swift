import Foundation

enum AppErrorMessageKey {
    case tripsLoad
    case tripsSave
    case tripsDelete
    case participantsLoad
    case participantsSave
    case participantsDelete
    case expensesLoad
    case expensesSave
    case expensesDelete
    case balancesLoad

    var resource: LocalizedStringResource {
        switch self {
        case .tripsLoad:
            "trips.error.load"
        case .tripsSave:
            "trips.error.save"
        case .tripsDelete:
            "trips.error.delete"
        case .participantsLoad:
            "participants.error.load"
        case .participantsSave:
            "participants.error.save"
        case .participantsDelete:
            "participants.error.delete"
        case .expensesLoad:
            "expenses.error.load"
        case .expensesSave:
            "expenses.error.save"
        case .expensesDelete:
            "expenses.error.delete"
        case .balancesLoad:
            "balances.error.load"
        }
    }
}

enum AppErrorMessage {
    static func userMessage(
        for _: Error,
        key: AppErrorMessageKey
    ) -> String {
        #if DEBUG
            print("[TripSplit] (key.resource.key): (String(reflecting: error))")
        #endif

        return String(localized: key.resource)
    }
}
