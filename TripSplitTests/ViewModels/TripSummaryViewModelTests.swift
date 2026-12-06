import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("TripSummaryViewModel")
struct TripSummaryViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(expenseRepository: ExpenseRepositorySpy) -> TripSummaryViewModel {
        let participantRepository = ParticipantRepositorySpy()
        participantRepository.participants[TestData.trip.id] = [TestData.participant, TestData.anotherParticipant]

        return TripSummaryViewModel(
            tripId: TestData.trip.id,
            expenseUseCase: DefaultExpenseUseCase(repository: expenseRepository),
            participantUseCase: DefaultParticipantUseCase(repository: participantRepository),
            settlementUseCase: DefaultSettlementUseCase(repository: SettlementRepositorySpy())
        )
    }

    private func makeExpense(
        amountCents: Int,
        currencyCode: String = "COP",
        occurredAt: Date = Date(timeIntervalSince1970: 1_800_000_000)
    ) -> Expense {
        Expense(
            tripId: TestData.trip.id,
            description: "Expense",
            amountCents: amountCents,
            currencyCode: currencyCode,
            paidByParticipantId: TestData.participant.id,
            occurredAt: occurredAt
        )
    }

    // MARK: - load

    @Test("Load Builds Totals Per Currency")
    func load_buildsTotalsPerCurrency() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [
            makeExpense(amountCents: 10000, currencyCode: "COP"),
            makeExpense(amountCents: 5000, currencyCode: "COP"),
            makeExpense(amountCents: 2500, currencyCode: "USD")
        ]
        let sut = makeSUT(expenseRepository: expenseRepository)

        await sut.load()

        #expect(sut.totalSpent.map(\.currencyCode) == ["COP", "USD"])
        #expect(sut.totalSpent.map(\.amountCents) == [15000, 2500])
    }

    @Test("Load Limits Recent Expenses To Three Newest First")
    func load_limitsRecentExpensesToThreeNewestFirst() async {
        let expenses = (0 ..< 4).map { day in
            makeExpense(
                amountCents: 1000,
                occurredAt: Date(timeIntervalSince1970: 1_800_000_000 + Double(day) * 86400)
            )
        }
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = expenses
        let sut = makeSUT(expenseRepository: expenseRepository)

        await sut.load()

        #expect(sut.recentExpenses.map(\.id) == expenses.reversed().prefix(3).map(\.id))
        #expect(sut.recentExpenses.first?.payerName == TestData.participant.name)
    }

    @Test("Load Includes Debts With Participant Names")
    func load_includesDebtsWithParticipantNames() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [TestData.expense]
        let sut = makeSUT(expenseRepository: expenseRepository)

        await sut.load()

        #expect(sut.debts.count == 1)
        #expect(sut.debts.first?.debtorName == TestData.anotherParticipant.name)
        #expect(sut.debts.first?.creditorName == TestData.participant.name)
        #expect(sut.debts.first?.amountCents == 6000)
    }

    // MARK: - refresh

    @Test("Refresh When Fetch Fails Keeps Previous Summary")
    func refresh_whenFetchFails_keepsPreviousSummary() async {
        let expenseRepository = ExpenseRepositorySpy()
        expenseRepository.expenses = [TestData.expense]
        let sut = makeSUT(expenseRepository: expenseRepository)
        await sut.load()

        expenseRepository.fetchError = MockRepositoryError.fetchFailed
        await sut.refresh()

        #expect(sut.totalSpent.map(\.amountCents) == [TestData.expense.amountCents])
        #expect(sut.errorMessage == String(localized: AppStrings.tripsLoadError))
    }
}
