import Foundation

enum ExpenseValidationError: Error, Equatable {
    case emptyDescription
    case invalidAmount
    case invalidCurrency
    case missingShares
    case sharesDoNotAddUp
}
