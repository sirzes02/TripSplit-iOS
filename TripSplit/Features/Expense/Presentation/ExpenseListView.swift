//
//  ExpenseListView.swift
//  TripSplit
//
//  Created by Santiago Varela on 4/12/26.
//

import SwiftUI

struct ExpenseListView: View {
    @State private var viewModel: ExpenseListViewModel
    @State private var activeForm: ExpenseFormRoute?
    @State private var expenseToDelete: Expense?

    private let tripId: UUID
    private let dependencies: AppDependencies

    init(tripId: UUID, dependencies: AppDependencies) {
        self.tripId = tripId
        self.dependencies = dependencies
        _viewModel = State(
            initialValue: ExpenseListViewModel(dependencies: dependencies)
        )
    }

    var body: some View {
        ZStack {
            TripSplitScreenBackground()

            Group {
                if viewModel.isLoading {
                    ProgressView(AppStrings.expensesLoading)
                        .controlSize(.large)
                        .tint(.tripSplitBlue)
                } else {
                    expenseList
                }
            }
        }
        .navigationTitle(AppStrings.expensesTitle)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    activeForm = .create
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(AppStrings.expensesAdd)
            }
        }
        .task {
            await viewModel.loadExpenses(for: tripId)
        }
        .sheet(item: $activeForm) { route in
            switch route {
            case .create:
                expenseForm()

            case let .edit(expense):
                expenseForm(expense: expense)
            }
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
        .alert(
            AppStrings.expensesDeleteTitle,
            isPresented: Binding(
                get: { expenseToDelete != nil },
                set: {
                    if !$0 {
                        expenseToDelete = nil
                    }
                }
            )
        ) {
            Button(AppStrings.generalDelete, role: .destructive) {
                guard let expenseToDelete else { return }

                Task {
                    await viewModel.deleteExpense(expenseToDelete)
                    self.expenseToDelete = nil
                }
            }

            Button(AppStrings.generalCancel, role: .cancel) {
                expenseToDelete = nil
            }
        } message: {
            Text(AppStrings.expensesDeleteMessage)
        }
    }

    private var expenseList: some View {
        List {
            ForEach(viewModel.expenses) { expense in
                Button {
                    activeForm = .edit(expense)
                } label: {
                    ExpenseRow(
                        expense: expense,
                        payerName: viewModel.payerName(for: expense),
                        formattedAmount: viewModel.formattedAmount(for: expense),
                        formattedDate: viewModel.formattedDate(for: expense)
                    )
                }
                .buttonStyle(.plain)
                .swipeActions {
                    Button {
                        expenseToDelete = expense
                    } label: {
                        Label(AppStrings.generalDelete, systemImage: "trash")
                    }
                    .tint(.red)
                }
            }
        }
        .overlay {
            if viewModel.expenses.isEmpty {
                emptyState
            }
        }
        .scrollContentBackground(.hidden)
        .listStyle(.insetGrouped)
        .listRowSpacing(8)
        .refreshable {
            await viewModel.refreshExpenses(for: tripId)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                AppStrings.expensesEmptyTitle,
                systemImage: "creditcard"
            )
        } description: {
            Text(AppStrings.expensesEmptyDescription)
        } actions: {
            Button(AppStrings.expensesAdd) {
                activeForm = .create
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func expenseForm(expense: Expense? = nil) -> some View {
        ExpenseFormView(
            tripId: tripId,
            participants: viewModel.participants,
            dependencies: dependencies,
            expense: expense,
            onSaved: {
                Task {
                    await viewModel.refreshExpenses(for: tripId)
                }
            }
        )
    }
}

private struct ExpenseRow: View {
    let expense: Expense
    let payerName: String
    let formattedAmount: String
    let formattedDate: String

    var body: some View {
        HStack(spacing: 12) {
            Image(
                systemName: expense.receiptAttachmentId == nil
                    ? "creditcard"
                    : "receipt"
            )
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(Color.accentColor)
            .frame(width: 44, height: 44)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(expense.description)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(
                    "\(payerName) · \(formattedDate)"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(formattedAmount)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }
}

private enum ExpenseFormRoute: Identifiable {
    case create
    case edit(Expense)

    var id: String {
        switch self {
        case .create:
            "create"
        case let .edit(expense):
            "edit-\(expense.id.uuidString)"
        }
    }
}

private enum ExpenseListPreviewData {
    static let expenseId = UUID()

    static let expense = Expense(
        id: expenseId,
        tripId: PreviewData.Trips.sanAndres.id,
        description: "Cena en la playa",
        amountCents: 120_000,
        currencyCode: "COP",
        paidByParticipantId: PreviewData.Participants.santiago.id,
        occurredAt: .now,
        shares: [
            ExpenseShare(
                expenseId: expenseId,
                participantId: PreviewData.Participants.santiago.id,
                shareBasisPoints: 10000,
                amountOwedCents: 120_000
            ),
        ]
    )
}

#Preview("No expenses") {
    NavigationStack {
        ExpenseListView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: AppDependencies(
                tripRepository: MockTripRepository(),
                participantRepository: MockParticipantRepository(
                    participants: PreviewData.Participants.all,
                    tripId: PreviewData.Trips.sanAndres.id
                ),
                expenseRepository: MockExpenseRepository(),
                settlementRepository: MockSettlementRepository()
            )
        )
    }
}

#Preview("Several expenses") {
    NavigationStack {
        ExpenseListView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: AppDependencies(
                tripRepository: MockTripRepository(),
                participantRepository: MockParticipantRepository(
                    participants: PreviewData.Participants.all,
                    tripId: PreviewData.Trips.sanAndres.id
                ),
                expenseRepository: MockExpenseRepository(
                    expenses: [ExpenseListPreviewData.expense]
                ),
                settlementRepository: MockSettlementRepository()
            )
        )
    }
}
