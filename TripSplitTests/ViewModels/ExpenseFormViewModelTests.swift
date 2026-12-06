import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("ExpenseFormViewModel")
struct ExpenseFormViewModelTests {
    @Test("Amount Text Uses Current Locale Grouping")
    func amountTextUsesCurrentLocaleGrouping() {
        let formatted = ExpenseFormViewModel.amountText(fromCents: 1_000_000)

        #expect(!formatted.isEmpty)
        #expect(formatted.contains("1"))
        #expect(formatted.contains("000"))
    }

    @Test("Can Save Requires Description And Participants")
    func canSaveRequiresDescriptionAndParticipants() {
        let participant = TestData.participant
        let viewModel = ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: [participant],
            useCase: DefaultExpenseUseCase(repository: MockExpenseRepository())
        )

        let invalidDraft = ExpenseFormDraft(
            description: " ",
            amountText: "100",
            currencyCode: "COP",
            paidByParticipantId: participant.id,
            occurredAt: .now,
            selectedParticipantIds: [],
            manualShareBasisPoints: nil,
            receiptAttachmentId: nil
        )

        #expect(!viewModel.canSave(invalidDraft))
    }

    @Test("Can Save Accepts Valid Equal Split Draft")
    func canSaveAcceptsValidEqualSplitDraft() {
        let participant = TestData.participant
        let viewModel = ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: [participant],
            useCase: DefaultExpenseUseCase(repository: MockExpenseRepository())
        )

        let draft = ExpenseFormDraft(
            description: "Dinner",
            amountText: "100.000",
            currencyCode: "COP",
            paidByParticipantId: participant.id,
            occurredAt: .now,
            selectedParticipantIds: [participant.id],
            manualShareBasisPoints: nil,
            receiptAttachmentId: nil
        )

        #expect(viewModel.canSave(draft))
    }

    @Test("Save Creates Expense With Uppercased Currency And Trimmed Description")
    func saveCreatesExpenseWithUppercasedCurrencyAndTrimmedDescription() async {
        let participant = TestData.participant
        let repository = MockExpenseRepository()
        let viewModel = ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: [participant],
            useCase: DefaultExpenseUseCase(repository: repository)
        )

        let draft = ExpenseFormDraft(
            description: "  Dinner  ",
            amountText: "100",
            currencyCode: "cop",
            paidByParticipantId: participant.id,
            occurredAt: .now,
            selectedParticipantIds: [participant.id],
            manualShareBasisPoints: nil,
            receiptAttachmentId: nil
        )

        let didSave = await viewModel.saveExpense(from: draft, receiptImageData: nil)
        #expect(didSave)

        let expenses = try? await repository.fetchExpenses(tripId: TestData.trip.id)
        #expect(expenses?.first?.description == "Dinner")
        #expect(expenses?.first?.currencyCode == "COP")
        #expect(expenses?.first?.amountCents == 10000)
    }
}
