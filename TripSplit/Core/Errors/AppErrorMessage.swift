import Foundation
import OSLog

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
    case settlementsSave

    var resource: LocalizedStringResource {
        switch self {
        case .tripsLoad:
            AppStrings.tripsLoadError
        case .tripsSave:
            AppStrings.tripsSaveError
        case .tripsDelete:
            AppStrings.tripsDeleteError
        case .participantsLoad:
            AppStrings.participantsLoadError
        case .participantsSave:
            AppStrings.participantsSaveError
        case .participantsDelete:
            AppStrings.participantsDeleteError
        case .expensesLoad:
            AppStrings.expensesLoadError
        case .expensesSave:
            AppStrings.expensesSaveError
        case .expensesDelete:
            AppStrings.expensesDeleteError
        case .balancesLoad:
            AppStrings.balancesLoadError
        case .settlementsSave:
            AppStrings.settlementsSaveError
        }
    }
}

enum AppErrorMessage {
    static func userMessage(
        for error: Error,
        key: AppErrorMessageKey
    ) -> String {
        let keyDescription = String(describing: key)
        #if DEBUG
            let errorDescription = String(reflecting: error)
            AppLogger.app.error(
                "Operation failed for key \(keyDescription, privacy: .public): \(errorDescription, privacy: .private)"
            )
        #else
            AppLogger.app.error(
                "Operation failed for key \(keyDescription, privacy: .public)"
            )
        #endif

        return String(localized: key.resource)
    }
}
