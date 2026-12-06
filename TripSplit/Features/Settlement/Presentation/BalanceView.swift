import SwiftUI

struct BalanceView: View {
    // MARK: - Properties

    @State private var viewModel: BalanceViewModel

    // MARK: - Init

    init(tripId: UUID, dependencies: AppDependencies) {
        _viewModel = State(
            initialValue: BalanceViewModel(
                tripId: tripId,
                useCase: dependencies.balanceUseCase
            )
        )
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            TripSplitScreenBackground()

            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .controlSize(.large)
                        .tint(.tripSplitBlue)
                } else if viewModel.debts.isEmpty {
                    ContentUnavailableView(
                        AppStrings.balancesEmptyTitle,
                        systemImage: "checkmark.circle",
                        description: Text(AppStrings.balancesEmptyDescription)
                    )
                } else {
                    List(viewModel.debts) { debt in
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.right.circle.fill")
                                .foregroundStyle(.orange)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(
                                    AppStrings.balancesDebtDescription(
                                        debtor: debt.debtorName,
                                        creditor: debt.creditorName
                                    )
                                )
                                .font(.body.weight(.semibold))

                                Text(
                                    Decimal(debt.amountCents) / 100,
                                    format: .currency(code: debt.currencyCode)
                                )
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.insetGrouped)
                    .listRowSpacing(8)
                }
            }
        }
        .navigationTitle(AppStrings.balancesTitle)
        .task {
            await viewModel.load()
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

// MARK: - Previews

#Preview("Balances") {
    NavigationStack {
        BalanceView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: PreviewData.dependencies(expenses: PreviewData.Expenses.all)
        )
    }
}

#Preview("No balances") {
    NavigationStack {
        BalanceView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: PreviewData.dependencies()
        )
    }
}
