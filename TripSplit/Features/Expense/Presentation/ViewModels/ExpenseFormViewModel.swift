import Foundation
import Observation

@Observable
final class ExpenseFormViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let expenseId: UUID
    private let useCase: any ExpenseUseCaseProtocol
    private let existingExpense: Expense?

    // MARK: - State

    let participants: [Participant]

    var description: String
    var amountText: String
    var currencyCode: String
    var occurredAt: Date
    var paidByParticipantId: UUID?
    var selectedParticipantIds: Set<UUID>
    var manualShareEnabled: Bool
    var sharePercentageTexts: [UUID: String]
    private(set) var receiptAttachmentId: UUID?
    private(set) var receiptImageData: Data?

    private(set) var isSaving = false
    var errorMessage: String?

    var isEditing: Bool {
        existingExpense != nil
    }

    var canSave: Bool {
        validationError == nil && !isSaving
    }

    var selectedParticipants: [Participant] {
        participants.filter { selectedParticipantIds.contains($0.id) }
    }

    // MARK: - Init

    init(
        tripId: UUID,
        participants: [Participant],
        useCase: any ExpenseUseCaseProtocol,
        expense: Expense? = nil
    ) {
        self.tripId = tripId
        self.participants = participants
        self.useCase = useCase
        existingExpense = expense
        expenseId = expense?.id ?? UUID()

        description = expense?.description ?? ""
        amountText = ExpenseFormFormatter.amountText(fromCents: expense?.amountCents)
        currencyCode = expense?.currencyCode ?? Self.defaultCurrencyCode
        occurredAt = expense?.occurredAt ?? .now
        paidByParticipantId = expense?.paidByParticipantId ?? participants.first?.id
        receiptAttachmentId = expense?.receiptAttachmentId

        let shares = expense?.shares ?? []
        selectedParticipantIds = shares.isEmpty
            ? Set(participants.map(\.id))
            : Set(shares.map(\.participantId))
        manualShareEnabled = Self.hasCustomShares(shares, participants: participants)
        sharePercentageTexts = Self.initialShareTexts(shares, participants: participants)
    }

    // MARK: - Input

    func normalizeAmountText() {
        let formattedText = ExpenseFormFormatter.formattedAmountText(amountText)
        if formattedText != amountText {
            amountText = formattedText
        }
    }

    func isSelected(_ participant: Participant) -> Bool {
        selectedParticipantIds.contains(participant.id)
    }

    func setSelected(_ isSelected: Bool, for participant: Participant) {
        if isSelected {
            selectedParticipantIds.insert(participant.id)
        } else {
            selectedParticipantIds.remove(participant.id)
        }
    }

    func sharePercentageText(for participant: Participant) -> String {
        sharePercentageTexts[participant.id] ?? "0"
    }

    func setSharePercentageText(_ text: String, for participant: Participant) {
        sharePercentageTexts[participant.id] = text
    }

    // MARK: - Receipt

    func loadExistingReceipt() async {
        guard let receiptAttachmentId else { return }

        do {
            receiptImageData = try useCase.fetchReceiptData(attachmentId: receiptAttachmentId)
        } catch {
            errorMessage = String(localized: AppStrings.invalidReceipt)
        }
    }

    func setReceiptImageData(_ data: Data?) {
        guard let data else {
            reportPhotoLoadingError()
            return
        }

        receiptImageData = data
    }

    func removeReceipt() {
        receiptImageData = nil
        receiptAttachmentId = nil
    }

    func reportPhotoLoadingError() {
        errorMessage = String(localized: AppStrings.invalidReceipt)
    }

    // MARK: - Save

    func save() async -> Bool {
        errorMessage = nil

        let expense: Expense
        switch makeValidatedExpense() {
        case let .success(validExpense):
            expense = validExpense
        case let .failure(error):
            errorMessage = message(for: error)
            return false
        }

        isSaving = true
        defer { isSaving = false }

        do {
            try await useCase.saveExpense(expense, receiptData: receiptImageData)
            return true
        } catch is CancellationError {
            return false
        } catch RepositoryError.invalidReceiptImage {
            errorMessage = String(localized: AppStrings.invalidReceipt)
            return false
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .expensesSave
            )
            return false
        }
    }

    // MARK: - Validation

    /// Form-level problems; the expense rules themselves live in `ExpenseValidator`.
    private enum ValidationError: Error {
        case amount
        case payer
        case participants
        case shares
        case expense(ExpenseValidationError)
    }

    private var validationError: ValidationError? {
        if case let .failure(error) = makeValidatedExpense() {
            return error
        }
        return nil
    }

    private func makeValidatedExpense() -> Result<Expense, ValidationError> {
        guard let amountCents = ExpenseFormFormatter.amountInCents(from: amountText) else {
            return .failure(.amount)
        }
        guard let payerId = paidByParticipantId, participants.contains(where: { $0.id == payerId }) else {
            return .failure(.payer)
        }
        let selectedParticipants = selectedParticipants
        guard !selectedParticipants.isEmpty else {
            return .failure(.participants)
        }
        guard let basisPoints = shareBasisPoints(for: selectedParticipants) else {
            return .failure(.shares)
        }

        let expense = makeExpense(
            amountCents: amountCents,
            payerId: payerId,
            shares: ExpenseShareCalculator.makeShares(
                expenseId: expenseId,
                amountCents: amountCents,
                participantIds: selectedParticipants.map(\.id),
                basisPoints: basisPoints
            )
        )

        do {
            try ExpenseValidator.validate(expense)
            return .success(expense)
        } catch {
            return .failure(.expense(error))
        }
    }

    /// Basis points for each selected participant, in order. Nil when a manual share is missing or invalid.
    private func shareBasisPoints(for participants: [Participant]) -> [Int]? {
        guard manualShareEnabled else {
            return ExpenseShareCalculator.equalBasisPoints(count: participants.count)
        }

        let values = participants.map {
            sharePercentageTexts[$0.id].flatMap(ExpenseFormFormatter.basisPoints(from:))
        }
        return values.contains(nil) ? nil : values.compactMap(\.self)
    }

    private func message(for error: ValidationError) -> String {
        switch error {
        case .expense(.emptyDescription):
            String(localized: AppStrings.descriptionRequired)
        case .amount, .expense(.invalidAmount):
            String(localized: AppStrings.amountRequired)
        case .expense(.invalidCurrency):
            String(localized: AppStrings.currencyRequired)
        case .payer:
            String(localized: AppStrings.payerRequired)
        case .participants, .expense(.missingShares):
            String(localized: AppStrings.selectSplit)
        case .shares, .expense(.sharesDoNotAddUp):
            String(localized: AppStrings.invalidShares)
        }
    }

    // MARK: - Shares

    private func makeExpense(amountCents: Int, payerId: UUID, shares: [ExpenseShare]) -> Expense {
        let attachmentId: UUID? = if receiptImageData != nil {
            receiptAttachmentId ?? UUID()
        } else {
            receiptAttachmentId
        }

        return Expense(
            id: expenseId,
            tripId: tripId,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            amountCents: amountCents,
            currencyCode: currencyCode
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .uppercased(),
            paidByParticipantId: payerId,
            occurredAt: occurredAt,
            createdAt: existingExpense?.createdAt ?? .now,
            receiptAttachmentId: attachmentId,
            shares: shares
        )
    }

    /// The device region's currency, so a phone set to Colombia starts with COP.
    private static var defaultCurrencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    private static func hasCustomShares(
        _ shares: [ExpenseShare],
        participants: [Participant]
    ) -> Bool {
        guard !shares.isEmpty else { return false }

        let sharedParticipants = participants.filter { participant in
            shares.contains { $0.participantId == participant.id }
        }
        let equalBasisPoints = ExpenseShareCalculator.equalBasisPoints(count: sharedParticipants.count)
        let equalShares = Dictionary(
            uniqueKeysWithValues: zip(sharedParticipants.map(\.id), equalBasisPoints)
        )
        return shares.contains { equalShares[$0.participantId] != $0.shareBasisPoints }
    }

    private static func initialShareTexts(
        _ shares: [ExpenseShare],
        participants: [Participant]
    ) -> [UUID: String] {
        if !shares.isEmpty {
            return Dictionary(uniqueKeysWithValues: shares.map {
                ($0.participantId, ExpenseFormFormatter.percentageText(from: $0.shareBasisPoints))
            })
        }

        let equalBasisPoints = ExpenseShareCalculator.equalBasisPoints(count: participants.count)
        return Dictionary(uniqueKeysWithValues: zip(participants.map(\.id), equalBasisPoints).map {
            ($0, ExpenseFormFormatter.percentageText(from: $1))
        })
    }
}
