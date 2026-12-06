import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ExpenseListViewModel")
struct ExpenseListViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(
        expenseRepository: ExpenseRepositorySpy,
        participantRepository: ParticipantRepositorySpy? = nil
    ) -> ExpenseListViewModel {
        ExpenseListViewModel(
            tripId: TestData.trip.id,
            expenseUseCase: DefaultExpenseUseCase(repository: expenseRepository),
            participantUseCase: DefaultParticipantUseCase(
                repository: participantRepository ?? makeParticipantRepository()
            )
        )
    }

    private func makeParticipantRepository() -> ParticipantRepositorySpy {
        let repository = ParticipantRepositorySpy()
        repository.participants[TestData.trip.id] = [TestData.participant, TestData.anotherParticipant]
        return repository
    }

    // MARK: - load

    @Test("Load When Use Cases Succeed Shows Expenses And Payer Names")
    func load_whenUseCasesSucceed_showsExpensesAndPayerNames() async throws {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [TestData.expense]
        let sut = makeSUT(expenseRepository: expenseRepository)

        await sut.load()

        let expense = try #require(sut.expenses.first)
        #expect(sut.expenses.count == 1)
        #expect(sut.payerName(for: expense) == TestData.participant.name)
        #expect(!sut.isLoading)
        #expect(sut.errorMessage == nil)
    }

    @Test("Load When Fetch Fails Sets Failed State And Error Message")
    func load_whenFetchFails_setsFailedStateAndErrorMessage() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.fetchError = MockRepositoryError.fetchFailed
        let sut = makeSUT(expenseRepository: expenseRepository)

        await sut.load()

        #expect(sut.expenses.isEmpty)
        #expect(sut.state.error != nil)
        #expect(sut.errorMessage == String(localized: AppStrings.expensesLoadError))
    }

    // MARK: - refresh

    @Test("Refresh When Fetch Fails Keeps Previous Expenses")
    func refresh_whenFetchFails_keepsPreviousExpenses() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [TestData.expense]
        let sut = makeSUT(expenseRepository: expenseRepository)
        await sut.load()

        expenseRepository.fetchError = MockRepositoryError.fetchFailed
        await sut.refresh()

        #expect(sut.expenses.map(\.id) == [TestData.expense.id])
        #expect(sut.errorMessage == String(localized: AppStrings.expensesLoadError))
    }

    // MARK: - delete

    @Test("Delete Removes Expense From List")
    func delete_removesExpenseFromList() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [TestData.expense]
        let sut = makeSUT(expenseRepository: expenseRepository)
        await sut.load()

        await sut.delete(TestData.expense)

        #expect(sut.expenses.isEmpty)
        #expect(expenseRepository.deleteCallCount == 1)
        #expect(sut.errorMessage == nil)
    }

    @Test("Delete When Repository Fails Keeps Expense And Sets Error Message")
    func delete_whenRepositoryFails_keepsExpenseAndSetsErrorMessage() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [TestData.expense]
        expenseRepository.deleteError = MockRepositoryError.deleteFailed
        let sut = makeSUT(expenseRepository: expenseRepository)
        await sut.load()

        await sut.delete(TestData.expense)

        #expect(sut.expenses.count == 1)
        #expect(sut.errorMessage == String(localized: AppStrings.expensesDeleteError))
    }

    // MARK: - payerName

    @Test("Payer Name When Payer Is Missing Returns Unknown Payer")
    func payerName_whenPayerIsMissing_returnsUnknownPayer() async {
        var expense = TestData.expense
        expense.paidByParticipantId = UUID()
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [expense]
        let sut = makeSUT(expenseRepository: expenseRepository)
        await sut.load()

        #expect(sut.payerName(for: expense) == String(localized: AppStrings.expensesUnknownPayer))
    }
}
