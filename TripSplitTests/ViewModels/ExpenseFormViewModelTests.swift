import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ExpenseFormViewModel")
struct ExpenseFormViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(
        participants: [Participant] = [TestData.participant],
        repository: MockExpenseRepository = MockExpenseRepository(),
        expense: Expense? = nil
    ) -> ExpenseFormViewModel {
        ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: participants,
            useCase: DefaultExpenseUseCase(repository: repository),
            expense: expense
        )
    }

    // MARK: - Formatting

    @Test("Amount Text Uses Current Locale Grouping")
    func amountTextUsesCurrentLocaleGrouping() {
        let formatted = ExpenseFormFormatter.amountText(fromCents: 1_000_000)

        #expect(!formatted.isEmpty)
        #expect(formatted.contains("1"))
        #expect(formatted.contains("000"))
    }

    // MARK: - Validation

    @Test("Can Save Requires Description And Participants")
    func canSaveRequiresDescriptionAndParticipants() {
        let sut = makeSUT()
        sut.description = " "
        sut.amountText = "100"
        sut.selectedParticipantIds = []

        #expect(!sut.canSave)
    }

    @Test("Can Save Accepts Valid Equal Split")
    func canSaveAcceptsValidEqualSplit() {
        let sut = makeSUT()
        sut.description = "Dinner"
        sut.amountText = "100.000"

        #expect(sut.canSave)
    }

    @Test("Can Save Rejects Manual Split That Does Not Add Up To 100%")
    func canSaveRejectsInvalidManualSplit() {
        let sut = makeSUT(participants: [TestData.participant, TestData.anotherParticipant])
        sut.description = "Dinner"
        sut.amountText = "100"
        sut.manualShareEnabled = true
        sut.setSharePercentageText("60", for: TestData.participant)
        sut.setSharePercentageText("30", for: TestData.anotherParticipant)

        #expect(!sut.canSave)
    }

    // MARK: - Init

    @Test("Init Defaults Currency To Device Region")
    func init_defaultsCurrencyToDeviceRegion() {
        let sut = makeSUT()

        #expect(sut.currencyCode == (Locale.current.currency?.identifier ?? "USD"))
    }

    // MARK: - Save

    @Test("Save Creates Expense With Uppercased Currency And Trimmed Description")
    func saveCreatesExpenseWithUppercasedCurrencyAndTrimmedDescription() async {
        let repository = MockExpenseRepository()
        let sut = makeSUT(repository: repository)
        sut.description = "  Dinner  "
        sut.amountText = "100"
        sut.currencyCode = "cop"

        let didSave = await sut.save()
        #expect(didSave)

        let expenses = try? await repository.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses?.first?.description == "Dinner")
        #expect(expenses?.first?.currencyCode == "COP")
        #expect(expenses?.first?.amountCents == 10000)
    }
}
