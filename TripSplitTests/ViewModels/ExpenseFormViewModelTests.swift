import Foundation
@testable import TripSplit
import XCTest

@MainActor
final class ExpenseFormViewModelTests: XCTestCase {
    func testAmountTextUsesCurrentLocaleGrouping() {
        let formatted = ExpenseFormViewModel.amountText(fromCents: 1_000_000)

        XCTAssertFalse(formatted.isEmpty)
        XCTAssertTrue(formatted.contains("1"))
        XCTAssertTrue(formatted.contains("000"))
    }

    func testCanSaveRequiresDescriptionAndParticipants() {
        let participant = TestData.participant
        let viewModel = ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: [participant],
            repository: MockExpenseRepository()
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

        XCTAssertFalse(viewModel.canSave(invalidDraft))
    }

    func testCanSaveAcceptsValidEqualSplitDraft() {
        let participant = TestData.participant
        let viewModel = ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: [participant],
            repository: MockExpenseRepository()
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

        XCTAssertTrue(viewModel.canSave(draft))
    }

    func testSaveCreatesExpenseWithUppercasedCurrencyAndTrimmedDescription() async {
        let participant = TestData.participant
        let repository = MockExpenseRepository()
        let viewModel = ExpenseFormViewModel(
            tripId: TestData.trip.id,
            participants: [participant],
            repository: repository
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
        XCTAssertTrue(didSave)

        let expenses = try? await repository.fetchExpenses(tripId: TestData.trip.id)
        XCTAssertEqual(expenses?.first?.description, "Dinner")
        XCTAssertEqual(expenses?.first?.currencyCode, "COP")
        XCTAssertEqual(expenses?.first?.amountCents, 10000)
    }
}
