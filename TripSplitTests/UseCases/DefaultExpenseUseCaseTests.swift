import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("DefaultExpenseUseCase")
struct DefaultExpenseUseCaseTests {
    // MARK: - SUT Factory

    private func makeSUT() -> (sut: DefaultExpenseUseCase, repository: ExpenseRepositorySpy) {
        let repository = ExpenseRepositorySpy()
        return (DefaultExpenseUseCase(repository: repository), repository)
    }

    // MARK: - saveExpense

    @Test("Save Expense When Invalid Does Not Call Repository")
    func saveExpense_whenInvalid_doesNotCallRepository() async {
        let (sut, repository) = makeSUT()
        var expense = TestData.expense
        expense.shares = []

        await #expect(throws: ExpenseValidationError.missingShares) {
            try await sut.saveExpense(expense, receiptData: nil)
        }

        #expect(repository.saveCallCount == 0)
    }

    @Test("Save Expense When Valid Forwards Expense And Receipt Data")
    func saveExpense_whenValid_forwardsExpenseAndReceiptData() async throws {
        let (sut, repository) = makeSUT()
        let receiptData = Data([0x01, 0x02])

        try await sut.saveExpense(TestData.expense, receiptData: receiptData)

        #expect(repository.saveCallCount == 1)
        #expect(repository.expenses.map(\.id) == [TestData.expense.id])
        #expect(repository.lastSavedReceiptData == receiptData)
    }
}
