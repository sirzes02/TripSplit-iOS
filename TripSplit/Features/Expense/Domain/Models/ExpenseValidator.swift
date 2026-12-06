import Foundation

enum ExpenseValidator {
    private static let isoCurrencyCodes = Set(Locale.Currency.isoCurrencies.map(\.identifier))

    static func validate(_ expense: Expense) throws(ExpenseValidationError) {
        if expense.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw .emptyDescription
        }
        if expense.amountCents <= 0 {
            throw .invalidAmount
        }
        if !isoCurrencyCodes.contains(expense.currencyCode) {
            throw .invalidCurrency
        }
        if expense.shares.isEmpty {
            throw .missingShares
        }

        let totalBasisPoints = expense.shares.reduce(0) { $0 + $1.shareBasisPoints }
        let totalCents = expense.shares.reduce(0) { $0 + $1.amountOwedCents }
        if totalBasisPoints != ExpenseShareCalculator.fullBasisPoints || totalCents != expense.amountCents {
            throw .sharesDoNotAddUp
        }
    }
}
