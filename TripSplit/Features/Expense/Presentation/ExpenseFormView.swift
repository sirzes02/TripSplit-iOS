//
//  ExpenseFormView.swift
//  TripSplit
//
//  Created by Santiago Varela on 4/12/26.
//

import PhotosUI
import SwiftUI
import UIKit

// swiftlint:disable:next type_body_length
struct ExpenseFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ExpenseFormViewModel

    @State private var description: String
    @State private var amountText: String
    @State private var currencyCode: String
    @State private var occurredAt: Date
    @State private var paidByParticipantId: UUID?
    @State private var selectedParticipantIds: Set<UUID>
    @State private var manualShareEnabled: Bool
    @State private var sharePercentageText: [UUID: String]
    @State private var receiptAttachmentId: UUID?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var receiptImageData: Data?

    private let tripId: UUID
    private let participants: [Participant]
    private let existingExpense: Expense?
    private let onSaved: () -> Void

    private var draft: ExpenseFormDraft {
        ExpenseFormDraft(
            description: description,
            amountText: amountText,
            currencyCode: currencyCode,
            paidByParticipantId: paidByParticipantId,
            occurredAt: occurredAt,
            selectedParticipantIds: selectedParticipantIds,
            manualShareBasisPoints: manualShareEnabled
                ? sharePercentageText.reduce(into: [UUID: Int]()) { result, entry in
                    if let basisPoints = basisPoints(from: entry.value) {
                        result[entry.key] = basisPoints
                    }
                }
                : nil,
            receiptAttachmentId: receiptAttachmentId
        )
    }

    // swiftlint:disable:next function_body_length
    init(
        tripId: UUID,
        participants: [Participant],
        dependencies: AppDependencies,
        expense: Expense? = nil,
        onSaved: @escaping () -> Void
    ) {
        self.tripId = tripId
        self.participants = participants
        existingExpense = expense
        self.onSaved = onSaved

        _viewModel = State(
            initialValue: ExpenseFormViewModel(
                tripId: tripId,
                participants: participants,
                repository: dependencies.expenseRepository,
                useCase: dependencies.expenseUseCase,
                expense: expense
            )
        )

        _description = State(initialValue: expense?.description ?? "")
        _amountText = State(
            initialValue: ExpenseFormViewModel.amountText(
                fromCents: expense?.amountCents
            )
        )
        _currencyCode = State(initialValue: expense?.currencyCode ?? "COP")
        _occurredAt = State(initialValue: expense?.occurredAt ?? .now)
        _paidByParticipantId = State(
            initialValue: expense?.paidByParticipantId ?? participants.first?.id
        )
        _receiptAttachmentId = State(
            initialValue: expense?.receiptAttachmentId
        )

        let initialParticipantIds = if let expense, !expense.shares.isEmpty {
            Set(expense.shares.map(\.participantId))
        } else {
            Set(participants.map(\.id))
        }
        _selectedParticipantIds = State(initialValue: initialParticipantIds)
        let hasCustomShares: Bool = {
            guard let expense, !expense.shares.isEmpty else { return false }
            let selectedParticipants = participants.filter { participant in
                expense.shares.contains { share in
                    share.participantId == participant.id
                }
            }
            let base = 10000 / max(selectedParticipants.count, 1)
            let remainder = 10000 % max(selectedParticipants.count, 1)
            let equalShares = Dictionary(
                uniqueKeysWithValues: selectedParticipants.enumerated().map { index, participant in
                    (participant.id, base + (index < remainder ? 1 : 0))
                }
            )
            return expense.shares.contains {
                equalShares[$0.participantId] != $0.shareBasisPoints
            }
        }()
        _manualShareEnabled = State(initialValue: hasCustomShares)
        _sharePercentageText = State(
            initialValue: Self.initialShareTexts(
                participants: participants,
                shares: expense?.shares
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(AppStrings.expenseDescriptionSection) {
                    TextField(
                        AppStrings.expenseDescriptionPlaceholder,
                        text: $description
                    )

                    HStack {
                        TextField(AppStrings.expenseAmount, text: $amountText)
                            .accessibilityIdentifier("expense.form.amount")
                            .keyboardType(.decimalPad)
                            .onChange(of: amountText) { _, newValue in
                                let formattedValue = formattedAmountText(newValue)
                                if formattedValue != newValue {
                                    amountText = formattedValue
                                }
                            }

                        TextField(AppStrings.expenseCurrency, text: $currencyCode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .frame(width: 80)
                    }
                }

                Section(AppStrings.expenseWhen) {
                    DatePicker(
                        AppStrings.expenseDateTime,
                        selection: $occurredAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section(AppStrings.expensePayer) {
                    if participants.isEmpty {
                        Text(AppStrings.expenseNoParticipants)
                            .foregroundStyle(.secondary)
                    } else {
                        Picker(
                            AppStrings.expensePayer,
                            selection: $paidByParticipantId
                        ) {
                            ForEach(participants) { participant in
                                Text(participant.name)
                                    .tag(Optional(participant.id))
                            }
                        }
                    }
                }

                splitBetweenSection

                manualSplitSection

                receiptSection
            }
            .scrollContentBackground(.hidden)
            .background(TripSplitScreenBackground())
            .navigationTitle(
                existingExpense == nil
                    ? AppStrings.expenseTitle
                    : AppStrings.expenseEditTitle
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.generalCancel) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(AppStrings.generalSave) {
                        Task { await saveExpense() }
                    }
                    .disabled(
                        !viewModel.canSave(draft)
                            || viewModel.isSaving
                    )
                    .accessibilityIdentifier("expense.form.save")
                }
            }
            .task {
                await loadExistingReceipt()
            }
            .onChange(of: selectedPhoto) { _, item in
                Task { await loadPhoto(from: item) }
            }
            .alert(
                AppStrings.errorTitle,
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: {
                        if !$0 {
                            viewModel.errorMessage = nil
                        }
                    }
                )
            ) {
                Button(AppStrings.generalAccept, role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private func participantSelection(for id: UUID) -> Binding<Bool> {
        Binding(
            get: { selectedParticipantIds.contains(id) },
            set: { isSelected in
                if isSelected {
                    selectedParticipantIds.insert(id)
                } else {
                    selectedParticipantIds.remove(id)
                }
            }
        )
    }

    private var splitBetweenSection: some View {
        Section(AppStrings.expenseSplitBetween) {
            ForEach(participants, id: \.id) { participant in
                participantToggle(for: participant)
            }
        }
    }

    private var manualSplitSection: some View {
        Section {
            Toggle(AppStrings.expenseCustomSplit, isOn: $manualShareEnabled)

            if manualShareEnabled {
                ForEach(participants.filter { selectedParticipantIds.contains($0.id) }) { participant in
                    HStack {
                        Text(participant.name)
                        Spacer()
                        TextField(
                            "0",
                            text: Binding(
                                get: { sharePercentageText[participant.id] ?? "0" },
                                set: { sharePercentageText[participant.id] = $0 }
                            )
                        )
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 70)
                        Text("%")
                    }
                }

                Text(AppStrings.expenseCustomSplitHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text(AppStrings.expenseSplitMode)
        }
    }

    private var receiptSection: some View {
        Section(AppStrings.expenseReceipt) {
            if
                let receiptImageData,
                let image = UIImage(data: receiptImageData)
            {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 220)

                Button(
                    AppStrings.expenseRemoveReceipt,
                    role: .destructive
                ) {
                    selectedPhoto = nil
                    self.receiptImageData = nil
                    receiptAttachmentId = nil
                }
            }

            PhotosPicker(
                selection: $selectedPhoto,
                matching: .images
            ) {
                Label(
                    AppStrings.expenseAddReceipt,
                    systemImage: "photo"
                )
            }
        }
    }

    private func participantToggle(for participant: Participant) -> some View {
        Toggle(
            isOn: participantSelection(for: participant.id)
        ) {
            Text(participant.name)
        }
    }

    private static func initialShareTexts(
        participants: [Participant],
        shares: [ExpenseShare]?
    ) -> [UUID: String] {
        if let shares, !shares.isEmpty {
            return Dictionary(uniqueKeysWithValues: shares.map {
                ($0.participantId, percentageText(from: $0.shareBasisPoints))
            })
        }

        guard !participants.isEmpty else { return [:] }
        let base = 10000 / participants.count
        let remainder = 10000 % participants.count
        return Dictionary(uniqueKeysWithValues: participants.enumerated().map { index, participant in
            (participant.id, percentageText(from: base + (index < remainder ? 1 : 0)))
        })
    }

    private static func percentageText(from basisPoints: Int) -> String {
        String(format: "%.2f", Double(basisPoints) / 100)
    }

    private func formattedAmountText(_ text: String) -> String {
        let locale = Locale.current
        let groupingSeparator = locale.groupingSeparator ?? "."
        let decimalSeparator = locale.decimalSeparator ?? ","
        let ungroupedText = text.replacingOccurrences(
            of: groupingSeparator,
            with: ""
        )
        let components = ungroupedText.split(
            separator: Character(decimalSeparator),
            maxSplits: 1,
            omittingEmptySubsequences: false
        )
        let integerDigits = components.first?.compactMap(\.wholeNumberValue) ?? []
        guard !integerDigits.isEmpty else {
            return ""
        }

        let integerValue = integerDigits.reduce(into: 0) { result, digit in
            result = min(result * 10 + digit, Int.max)
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = locale
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0

        let groupedInteger = formatter.string(
            from: NSNumber(value: integerValue)
        ) ?? String(integerValue)

        guard components.count == 2 else {
            return groupedInteger
        }

        let fractionDigits = components[1]
            .compactMap(\.wholeNumberValue)
            .prefix(2)
            .map(String.init)
            .joined()

        return groupedInteger + decimalSeparator + fractionDigits
    }

    private func basisPoints(from text: String) -> Int? {
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value >= 0 else { return nil }
        return Int((value * 100).rounded())
    }

    private func loadExistingReceipt() async {
        guard
            let attachmentId = receiptAttachmentId,
            let data = await viewModel.loadReceiptData(attachmentId: attachmentId)
        else {
            return
        }

        receiptImageData = data
    }

    private func loadPhoto(from item: PhotosPickerItem?) async {
        guard let item else { return }

        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                viewModel.reportPhotoLoadingError()
                return
            }

            receiptImageData = data
        } catch {
            viewModel.reportPhotoLoadingError()
        }
    }

    private func saveExpense() async {
        let didSave = await viewModel.saveExpense(
            from: draft,
            receiptImageData: receiptImageData
        )

        if didSave {
            onSaved()
            dismiss()
        }
    }
}

private enum ExpenseFormPreviewData {
    static let expenseId = UUID()
    static let participants = PreviewData.Participants.all

    static let expense = Expense(
        id: expenseId,
        tripId: PreviewData.Trips.sanAndres.id,
        description: "Cena en la playa",
        amountCents: 120_000,
        currencyCode: "COP",
        paidByParticipantId: participants[0].id,
        occurredAt: .now,
        shares: participants.enumerated().map { index, participant in
            ExpenseShare(
                expenseId: expenseId,
                participantId: participant.id,
                shareBasisPoints: index == 0 ? 3334 : 3333,
                amountOwedCents: 40000
            )
        }
    )
}

#Preview("Create expense") {
    ExpenseFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        participants: PreviewData.Participants.all,
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(),
            participantRepository: MockParticipantRepository(
                participants: PreviewData.Participants.empty,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(),
            settlementRepository: MockSettlementRepository()
        ),
        onSaved: {}
    )
}

#Preview("Edit expense") {
    ExpenseFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        participants: ExpenseFormPreviewData.participants,
        dependencies: AppDependencies(
            tripRepository: MockTripRepository(),
            participantRepository: MockParticipantRepository(
                participants: ExpenseFormPreviewData.participants,
                tripId: PreviewData.Trips.sanAndres.id
            ),
            expenseRepository: MockExpenseRepository(
                expenses: [ExpenseFormPreviewData.expense]
            ),
            settlementRepository: MockSettlementRepository()
        ),
        expense: ExpenseFormPreviewData.expense,
        onSaved: {}
    )
}
