//
//  ExpenseFormViewModel.swift
//  TripSplit
//
//  Created by Santiago Varela on 4/12/26.
//

import Foundation
import Observation
import UIKit

struct ExpenseFormDraft {
    let description: String
    let amountText: String
    let currencyCode: String
    let paidByParticipantId: UUID?
    let occurredAt: Date
    let selectedParticipantIds: Set<UUID>
    /// Basis points per selected participant. Nil keeps the automatic equal split.
    let manualShareBasisPoints: [UUID: Int]?
    let receiptAttachmentId: UUID?
}

@MainActor
@Observable
final class ExpenseFormViewModel {
    private let tripId: UUID
    private let participants: [Participant]
    private let repository: any ExpenseRepositoryProtocol
    private let existingExpense: Expense?

    private(set) var isSaving = false
    var errorMessage: String?

    init(
        tripId: UUID,
        participants: [Participant],
        repository: any ExpenseRepositoryProtocol,
        expense: Expense? = nil
    ) {
        self.tripId = tripId
        self.participants = participants
        self.repository = repository
        existingExpense = expense
    }

    static func amountText(fromCents cents: Int?) -> String {
        guard let cents else { return "" }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = .current
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        return formatter.string(
            from: NSNumber(value: Double(cents) / 100)
        ) ?? ""
    }

    func canSave(_ draft: ExpenseFormDraft) -> Bool {
        validationError(for: draft) == nil
    }

    func loadReceiptData(attachmentId: UUID) async -> Data? {
        do {
            return try repository.fetchReceiptData(attachmentId: attachmentId)
        } catch {
            errorMessage = String(localized: "expenses.error.invalidReceipt")
            return nil
        }
    }

    func saveExpense(
        from draft: ExpenseFormDraft,
        receiptImageData: Data?
    ) async -> Bool {
        errorMessage = nil

        if let error = validationError(for: draft) {
            errorMessage = message(for: error)
            return false
        }

        guard
            let amountCents = amountInCents(from: draft.amountText),
            let payerId = draft.paidByParticipantId
        else {
            errorMessage = String(localized: "expenses.error.invalidData")
            return false
        }

        let includedParticipants = participants.filter {
            draft.selectedParticipantIds.contains($0.id)
        }

        guard !includedParticipants.isEmpty else {
            errorMessage = String(localized: "expenses.error.selectSplit")
            return false
        }

        let jpegData: Data?
        if let receiptImageData {
            guard
                let image = UIImage(data: receiptImageData),
                let convertedData = image.jpegData(compressionQuality: 0.8)
            else {
                errorMessage = String(localized: "expenses.error.invalidReceipt")
                return false
            }
            jpegData = convertedData
        } else {
            jpegData = nil
        }

        isSaving = true
        defer { isSaving = false }

        let expenseId = existingExpense?.id ?? UUID()
        let attachmentId: UUID? = if jpegData != nil {
            draft.receiptAttachmentId ?? UUID()
        } else {
            draft.receiptAttachmentId
        }

        let expense = Expense(
            id: expenseId,
            tripId: tripId,
            description: draft.description.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            amountCents: amountCents,
            currencyCode: draft.currencyCode
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .uppercased(),
            paidByParticipantId: payerId,
            occurredAt: draft.occurredAt,
            createdAt: existingExpense?.createdAt ?? .now,
            receiptAttachmentId: attachmentId,
            shares: makeShares(
                expenseId: expenseId,
                amountCents: amountCents,
                participants: includedParticipants,
                manualShareBasisPoints: draft.manualShareBasisPoints
            )
        )

        do {
            try await repository.saveExpense(expense, receiptData: jpegData)
            return true
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .expensesSave
            )
            return false
        }
    }

    func reportPhotoLoadingError() {
        errorMessage = String(localized: "expenses.error.invalidReceipt")
    }

    private enum ValidationError {
        case description
        case amount
        case currency
        case payer
        case participants
        case shares
    }

    private func validationError(
        for draft: ExpenseFormDraft
    ) -> ValidationError? {
        if draft.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .description
        }

        if amountInCents(from: draft.amountText) == nil {
            return .amount
        }

        let currency = draft.currencyCode.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        if currency.count != 3 || !currency.allSatisfy(\.isLetter) {
            return .currency
        }

        guard
            let payerId = draft.paidByParticipantId,
            participants.contains(where: { $0.id == payerId })
        else {
            return .payer
        }

        let selectedParticipants = participants.filter {
            draft.selectedParticipantIds.contains($0.id)
        }
        if selectedParticipants.isEmpty {
            return .participants
        }

        if let manualShareBasisPoints = draft.manualShareBasisPoints {
            let hasAllShares = selectedParticipants.allSatisfy {
                manualShareBasisPoints[$0.id] != nil
            }
            if !hasAllShares || selectedParticipants.reduce(0, {
                $0 + (manualShareBasisPoints[$1.id] ?? 0)
            }) != 10000 {
                return .shares
            }
        }

        return nil
    }

    private func message(for error: ValidationError) -> String {
        switch error {
        case .description:
            String(localized: "expenses.error.description")
        case .amount:
            String(localized: "expenses.error.amount")
        case .currency:
            String(localized: "expenses.error.currency")
        case .payer:
            String(localized: "expenses.error.payer")
        case .participants:
            String(localized: "expenses.error.selectSplit")
        case .shares:
            String(localized: "expenses.error.invalidShares")
        }
    }

    private func amountInCents(from text: String) -> Int? {
        let locale = Locale.current
        let groupingSeparator = locale.groupingSeparator ?? "."
        let decimalSeparator = locale.decimalSeparator ?? ","

        let normalized = text
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")

        guard
            let amount = Decimal(
                string: normalized,
                locale: Locale(identifier: "en_US_POSIX")
            ),
            amount > 0
        else {
            return nil
        }

        var cents = amount * 100
        var roundedCents = Decimal()
        NSDecimalRound(&roundedCents, &cents, 0, .plain)

        let result = NSDecimalNumber(decimal: roundedCents).intValue
        return result > 0 ? result : nil
    }

    private func makeShares(
        expenseId: UUID,
        amountCents: Int,
        participants: [Participant],
        manualShareBasisPoints: [UUID: Int]?
    ) -> [ExpenseShare] {
        let basisPoints: [Int]
        if let manualShareBasisPoints {
            basisPoints = participants.map { manualShareBasisPoints[$0.id] ?? 0 }
        } else {
            let count = participants.count
            let baseBasisPoints = 10000 / count
            let basisPointsRemainder = 10000 % count
            basisPoints = participants.indices.map {
                baseBasisPoints + ($0 < basisPointsRemainder ? 1 : 0)
            }
        }

        var allocatedCents = 0

        return participants.enumerated().map { index, participant in
            let amountOwedCents: Int
            if index == participants.index(before: participants.endIndex) {
                amountOwedCents = amountCents - allocatedCents
            } else {
                amountOwedCents = (amountCents * basisPoints[index]) / 10000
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
}
