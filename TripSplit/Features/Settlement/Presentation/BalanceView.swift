import SwiftUI

struct BalanceView: View {
    @State private var viewModel: BalanceViewModel
    private let tripId: UUID

    init(tripId: UUID, dependencies: AppDependencies) {
        self.tripId = tripId
        _viewModel = State(initialValue: BalanceViewModel(dependencies: dependencies))
    }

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
                                Text(verbatim: debt.debtorName + " debe a " + debt.creditorName)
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
            await viewModel.load(tripId: tripId)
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

#Preview("Balances") {
    NavigationStack {
        BalanceView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: BalancePreviewData.dependencies(
                expenses: [BalancePreviewData.expense]
            )
        )
    }
}

#Preview("No balances") {
    NavigationStack {
        BalanceView(
            tripId: PreviewData.Trips.sanAndres.id,
            dependencies: BalancePreviewData.dependencies(expenses: [])
        )
    }
}
