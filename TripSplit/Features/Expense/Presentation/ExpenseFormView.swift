import PhotosUI
import SwiftUI
import UIKit

struct ExpenseFormView: View {
    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ExpenseFormViewModel
    @State private var selectedPhoto: PhotosPickerItem?

    private let onSaved: () -> Void

    // MARK: - Init

    init(
        tripId: UUID,
        participants: [Participant],
        dependencies: AppDependencies,
        expense: Expense? = nil,
        onSaved: @escaping () -> Void
    ) {
        self.onSaved = onSaved
        _viewModel = State(
            initialValue: ExpenseFormViewModel(
                tripId: tripId,
                participants: participants,
                useCase: dependencies.expenseUseCase,
                expense: expense
            )
        )
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                Section(AppStrings.expenseDescriptionSection) {
                    TextField(
                        AppStrings.expenseDescriptionPlaceholder,
                        text: $viewModel.description
                    )

                    HStack {
                        TextField(AppStrings.expenseAmount, text: $viewModel.amountText)
                            .accessibilityIdentifier("expense.form.amount")
                            .keyboardType(.decimalPad)
                            .onChange(of: viewModel.amountText) {
                                viewModel.normalizeAmountText()
                            }

                        TextField(AppStrings.expenseCurrency, text: $viewModel.currencyCode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .frame(width: 80)
                    }
                }

                Section(AppStrings.expenseWhen) {
                    DatePicker(
                        AppStrings.expenseDateTime,
                        selection: $viewModel.occurredAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section(AppStrings.expensePayer) {
                    if viewModel.participants.isEmpty {
                        Text(AppStrings.expenseNoParticipants)
                            .foregroundStyle(.secondary)
                    } else {
                        Picker(
                            AppStrings.expensePayer,
                            selection: $viewModel.paidByParticipantId
                        ) {
                            ForEach(viewModel.participants) { participant in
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
                viewModel.isEditing
                    ? AppStrings.expenseEditTitle
                    : AppStrings.expenseTitle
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
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("expense.form.save")
                }
            }
            .task {
                await viewModel.loadExistingReceipt()
            }
            .onChange(of: selectedPhoto) { _, item in
                Task { await loadPhoto(from: item) }
            }
            .alert(
                AppStrings.errorTitle,
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { isPresented in
                        if !isPresented {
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

    // MARK: - Subviews

    private var splitBetweenSection: some View {
        Section(AppStrings.expenseSplitBetween) {
            ForEach(viewModel.participants) { participant in
                Toggle(
                    isOn: Binding(
                        get: { viewModel.isSelected(participant) },
                        set: { viewModel.setSelected($0, for: participant) }
                    )
                ) {
                    Text(participant.name)
                }
            }
        }
    }

    private var manualSplitSection: some View {
        Section {
            Toggle(AppStrings.expenseCustomSplit, isOn: $viewModel.manualShareEnabled)

            if viewModel.manualShareEnabled {
                ForEach(viewModel.selectedParticipants) { participant in
                    HStack {
                        Text(participant.name)
                        Spacer()
                        TextField(
                            "0",
                            text: Binding(
                                get: { viewModel.sharePercentageText(for: participant) },
                                set: { viewModel.setSharePercentageText($0, for: participant) }
                            )
                        )
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 70)
                        Text(verbatim: "%")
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
                let receiptImageData = viewModel.receiptImageData,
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
                    viewModel.removeReceipt()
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

    // MARK: - Actions

    private func loadPhoto(from item: PhotosPickerItem?) async {
        guard let item else { return }

        do {
            let data = try await item.loadTransferable(type: Data.self)
            viewModel.setReceiptImageData(data)
        } catch {
            viewModel.reportPhotoLoadingError()
        }
    }

    private func saveExpense() async {
        guard await viewModel.save() else { return }
        onSaved()
        dismiss()
    }
}

// MARK: - Previews

#Preview("Create expense") {
    ExpenseFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        participants: PreviewData.Participants.all,
        dependencies: PreviewData.dependencies(),
        onSaved: {}
    )
}

#Preview("Edit expense") {
    ExpenseFormView(
        tripId: PreviewData.Trips.sanAndres.id,
        participants: PreviewData.Participants.all,
        dependencies: PreviewData.dependencies(expenses: PreviewData.Expenses.all),
        expense: PreviewData.Expenses.beachDinner,
        onSaved: {}
    )
}
