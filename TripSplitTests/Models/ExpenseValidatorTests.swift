import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ExpenseValidator")
struct ExpenseValidatorTests {
    // MARK: - validate

    @Test("Validate Accepts A Valid Expense")
    func validate_acceptsAValidExpense() throws {
        try ExpenseValidator.validate(TestData.expense)
    }

    @Test("Validate Rejects Empty Description")
    func validate_rejectsEmptyDescription() {
        var expense = TestData.expense
        expense.description = "   "

        #expect(throws: ExpenseValidationError.emptyDescription) {
            try ExpenseValidator.validate(expense)
        }
    }

    @Test("Validate Rejects Non Positive Amount")
    func validate_rejectsNonPositiveAmount() {
        var expense = TestData.expense
        expense.amountCents = -100

        #expect(throws: ExpenseValidationError.invalidAmount) {
            try ExpenseValidator.validate(expense)
        }
    }

    @Test("Validate Rejects Unknown Currency")
    func validate_rejectsUnknownCurrency() {
        var expense = TestData.expense
        expense.currencyCode = "ZZZ"

        #expect(throws: ExpenseValidationError.invalidCurrency) {
            try ExpenseValidator.validate(expense)
        }
    }

    @Test("Validate Rejects Lowercase Currency")
    func validate_rejectsLowercaseCurrency() {
        var expense = TestData.expense
        expense.currencyCode = "cop"

        #expect(throws: ExpenseValidationError.invalidCurrency) {
            try ExpenseValidator.validate(expense)
        }
    }

    @Test("Validate Rejects Expense Without Shares")
    func validate_rejectsExpenseWithoutShares() {
        var expense = TestData.expense
        expense.shares = []

        #expect(throws: ExpenseValidationError.missingShares) {
            try ExpenseValidator.validate(expense)
        }
    }

    @Test("Validate Rejects Shares That Do Not Add Up To The Amount")
    func validate_rejectsSharesThatDoNotAddUpToTheAmount() {
        var expense = TestData.expense
        expense.amountCents += 1

        #expect(throws: ExpenseValidationError.sharesDoNotAddUp) {
            try ExpenseValidator.validate(expense)
        }
    }
}
