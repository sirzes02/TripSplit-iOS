import Foundation
import Observation

@Observable
final class ExpenseFormViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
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

        description = expense?.description ?? ""
        amountText = ExpenseFormFormatter.amountText(fromCents: expense?.amountCents)
        currencyCode = expense?.currencyCode ?? "COP"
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

        if let validationError {
            errorMessage = message(for: validationError)
            return false
        }

        guard
            let amountCents = ExpenseFormFormatter.amountInCents(from: amountText),
            let payerId = paidByParticipantId
        else {
            errorMessage = String(localized: AppStrings.invalidExpenseData)
            return false
        }

        isSaving = true
        defer { isSaving = false }

        let expense = makeExpense(amountCents: amountCents, payerId: payerId)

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

    private enum ValidationError {
        case description
        case amount
        case currency
        case payer
        case participants
        case shares
    }

    /// Basis points per selected participant. Nil keeps the automatic equal split.
    private var manualShareBasisPoints: [UUID: Int]? {
        guard manualShareEnabled else { return nil }

        return sharePercentageTexts.reduce(into: [UUID: Int]()) { result, entry in
            if let basisPoints = ExpenseFormFormatter.basisPoints(from: entry.value) {
                result[entry.key] = basisPoints
            }
        }
    }

    private var validationError: ValidationError? {
        if description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .description
        }

        if ExpenseFormFormatter.amountInCents(from: amountText) == nil {
            return .amount
        }

        let currency = currencyCode.trimmingCharacters(in: .whitespacesAndNewlines)
        if currency.count != 3 || !currency.allSatisfy(\.isLetter) {
            return .currency
        }

        guard
            let payerId = paidByParticipantId,
            participants.contains(where: { $0.id == payerId })
        else {
            return .payer
        }

        let selectedParticipants = selectedParticipants
        if selectedParticipants.isEmpty {
            return .participants
        }

        if let manualShareBasisPoints {
            let hasAllShares = selectedParticipants.allSatisfy {
                manualShareBasisPoints[$0.id] != nil
            }
            let totalBasisPoints = selectedParticipants.reduce(0) {
                $0 + (manualShareBasisPoints[$1.id] ?? 0)
            }
            if !hasAllShares || totalBasisPoints != ExpenseFormFormatter.fullShareBasisPoints {
                return .shares
            }
        }

        return nil
    }

    private func message(for error: ValidationError) -> String {
        switch error {
        case .description:
            String(localized: AppStrings.descriptionRequired)
        case .amount:
            String(localized: AppStrings.amountRequired)
        case .currency:
            String(localized: AppStrings.currencyRequired)
        case .payer:
            String(localized: AppStrings.payerRequired)
        case .participants:
            String(localized: AppStrings.selectSplit)
        case .shares:
            String(localized: AppStrings.invalidShares)
        }
    }

    // MARK: - Shares

    private func makeExpense(amountCents: Int, payerId: UUID) -> Expense {
        let expenseId = existingExpense?.id ?? UUID()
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
            shares: makeShares(
                expenseId: expenseId,
                amountCents: amountCents,
                participants: selectedParticipants
            )
        )
    }

    private func makeShares(
        expenseId: UUID,
        amountCents: Int,
        participants: [Participant]
    ) -> [ExpenseShare] {
        let basisPoints: [Int] = if let manualShareBasisPoints {
            participants.map { manualShareBasisPoints[$0.id] ?? 0 }
        } else {
            ExpenseFormFormatter.equalBasisPoints(count: participants.count)
        }

        var allocatedCents = 0

        return participants.enumerated().map { index, participant in
            let amountOwedCents: Int
            if index == participants.index(before: participants.endIndex) {
                amountOwedCents = amountCents - allocatedCents
            } else {
                amountOwedCents = (amountCents * basisPoints[index]) / ExpenseFormFormatter.fullShareBasisPoints
                allocatedCents += amountOwedCents
            }

            return ExpenseShare(
                expenseId: expenseId,
                participantId: participant.id,
                shareBasisPoints: basisPoints[index],
                amountOwedCents: amountOwedCents
            )
        }
    }

    private static func hasCustomShares(
        _ shares: [ExpenseShare],
        participants: [Participant]
    ) -> Bool {
        guard !shares.isEmpty else { return false }

        let sharedParticipants = participants.filter { participant in
            shares.contains { $0.participantId == participant.id }
        }
        let equalBasisPoints = ExpenseFormFormatter.equalBasisPoints(count: sharedParticipants.count)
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

        let equalBasisPoints = ExpenseFormFormatter.equalBasisPoints(count: participants.count)
        return Dictionary(uniqueKeysWithValues: zip(participants.map(\.id), equalBasisPoints).map {
            ($0, ExpenseFormFormatter.percentageText(from: $1))
        })
    }
}
