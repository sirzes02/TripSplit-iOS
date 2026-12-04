import SwiftUI

struct TripDetailView: View {
    @State private var trip: Trip
    @State private var summaryViewModel: TripSummaryViewModel
    @State private var showingEditTrip = false
    @State private var showingAddExpense = false
    @State private var showingAddParticipant = false

    private let dependencies: AppDependencies

    init(trip: Trip, dependencies: AppDependencies) {
        _trip = State(initialValue: trip)
        _summaryViewModel = State(
            initialValue: TripSummaryViewModel(dependencies: dependencies)
        )
        self.dependencies = dependencies
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                TripOverviewHeader(trip: trip)
                TripQuickActions(
                    onAddExpense: { showingAddExpense = true },
                    onAddParticipant: { showingAddParticipant = true }
                )
                TripSummaryStats(
                    participantCount: summaryViewModel.participants.count,
                    totals: summaryViewModel.totalSpent
                )
                TripRecentExpensesSection(
                    expenses: summaryViewModel.recentExpenses
                )
                TripBalancesSection(debts: summaryViewModel.debts)
                TripManagementLinks(
                    trip: trip,
                    dependencies: dependencies
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(TripSplitScreenBackground())
        .navigationTitle(trip.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingEditTrip = true
                } label: {
                    Label("trips.edit.title", systemImage: "pencil")
                }
            }
        }
        .task {
            await summaryViewModel.load(tripId: trip.id)
        }
        .refreshable {
            await summaryViewModel.load(tripId: trip.id)
        }
        .overlay {
            if summaryViewModel.isLoading {
                ProgressView()
                    .controlSize(.large)
                    .tint(Color.tripSplitBlue)
            }
        }
        .sheet(isPresented: $showingEditTrip) {
            TripFormView(
                trip: trip,
                dependencies: dependencies,
                onSaved: { updatedTrip in
                    trip = updatedTrip
                }
            )
        }
        .sheet(isPresented: $showingAddParticipant) {
            ParticipantFormView(
                tripId: trip.id,
                dependencies: dependencies
            )
        }
        .sheet(isPresented: $showingAddExpense) {
            ExpenseFormView(
                tripId: trip.id,
                participants: summaryViewModel.participants,
                dependencies: dependencies,
                onSaved: {}
            )
        }
        .onChange(of: showingAddParticipant) { _, isPresented in
            guard !isPresented else { return }
            Task {
                await summaryViewModel.load(tripId: trip.id)
            }
        }
        .onChange(of: showingAddExpense) { _, isPresented in
            guard !isPresented else { return }
            Task {
                await summaryViewModel.load(tripId: trip.id)
            }
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { summaryViewModel.errorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        summaryViewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button("general.alert.accept", role: .cancel) {
                summaryViewModel.errorMessage = nil
            }
        } message: {
            Text(summaryViewModel.errorMessage ?? "")
        }
    }
}

private struct TripOverviewHeader: View {
    let trip: Trip

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                TripSplitIconBadge(systemImage: "airplane", tint: .tripSplitBlue)

                Spacer()

                Image(systemName: "calendar")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(verbatim: trip.destination)
                    .font(.title2.weight(.bold))

                Text(
                    verbatim: trip.startDate.formattedDate()
                        + " – "
                        + trip.endDate.formattedDate()
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .tripSplitCard()
    }
}

private struct TripQuickActions: View {
    let onAddExpense: () -> Void
    let onAddParticipant: () -> Void

    var body: some View {
        ViewThatFits {
            HStack(spacing: 12) {
                actionButton(
                    title: "Add expense",
                    systemImage: "plus.circle.fill",
                    accessibilityIdentifier: "trip.detail.add-expense",
                    action: onAddExpense
                )
                actionButton(
                    title: "Add participant",
                    systemImage: "person.badge.plus",
                    accessibilityIdentifier: "trip.detail.add-participant",
                    action: onAddParticipant
                )
            }

            VStack(spacing: 12) {
                actionButton(
                    title: "Add expense",
                    systemImage: "plus.circle.fill",
                    accessibilityIdentifier: "trip.detail.add-expense",
                    action: onAddExpense
                )
                actionButton(
                    title: "Add participant",
                    systemImage: "person.badge.plus",
                    accessibilityIdentifier: "trip.detail.add-participant",
                    action: onAddParticipant
                )
            }
        }
    }

    private func actionButton(
        title: LocalizedStringKey,
        systemImage: String,
        accessibilityIdentifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.tripSplitBlue)
        .accessibilityIdentifier(accessibilityIdentifier)
    }
}

private struct TripSummaryStats: View {
    let participantCount: Int
    let totals: [TripSummaryTotal]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            TripSplitSectionHeader("Trip overview")

            HStack(spacing: 12) {
                TripStatCard(
                    title: "Participants",
                    value: String(participantCount),
                    systemImage: "person.2.fill",
                    tint: .tripSplitTeal
                )

                VStack(alignment: .leading, spacing: 8) {
                    Label("Total spent", systemImage: "banknote")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if totals.isEmpty {
                        Text("No expenses yet")
                            .font(.subheadline.weight(.semibold))
                    } else {
                        ForEach(totals) { total in
                            Text(
                                Decimal(total.amountCents) / Decimal(100),
                                format: .currency(code: total.currencyCode)
                            )
                            .font(.subheadline.weight(.semibold))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }
}

private struct TripStatCard: View {
    let title: LocalizedStringKey
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)

            Text(verbatim: value)
                .font(.title2.weight(.bold))

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct TripRecentExpensesSection: View {
    let expenses: [TripSummaryExpense]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Recent expenses", systemImage: "creditcard")
                .font(.headline)

            if expenses.isEmpty {
                TripSummaryEmptyRow(
                    title: "No expenses yet",
                    systemImage: "creditcard"
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(expenses) { expense in
                        TripExpenseSummaryRow(expense: expense)
                        if expense.id != expenses.last?.id {
                            Divider()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .tripSplitCard()
            }
        }
    }
}

private struct TripExpenseSummaryRow: View {
    let expense: TripSummaryExpense

    var body: some View {
        HStack(spacing: 12) {
            TripSplitIconBadge(systemImage: "creditcard", tint: .tripSplitBlue)

            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: expense.description)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Text(
                    verbatim: expense.payerName
                        + " · "
                        + expense.occurredAt.formatted(
                            .dateTime.month(.abbreviated).day()
                        )
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(
                Decimal(expense.amountCents) / Decimal(100),
                format: .currency(code: expense.currencyCode)
            )
            .font(.subheadline.weight(.semibold))
        }
        .padding(.vertical, 12)
    }
}

private struct TripBalancesSection: View {
    let debts: [DebtSummary]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Balances", systemImage: "arrow.left.arrow.right")
                .font(.headline)

            if debts.isEmpty {
                TripSummaryEmptyRow(
                    title: "All settled",
                    systemImage: "checkmark.circle.fill",
                    tint: .tripSplitTeal
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(debts.prefix(3)) { debt in
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.right.circle.fill")
                                .foregroundStyle(.orange)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(
                                    verbatim: debt.debtorName
                                        + " owes "
                                        + debt.creditorName
                                )
                                .font(.subheadline.weight(.semibold))

                                Text(
                                    Decimal(debt.amountCents) / Decimal(100),
                                    format: .currency(code: debt.currencyCode)
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()
                        }
                        .padding(.vertical, 12)

                        if debt.id != debts.prefix(3).last?.id {
                            Divider()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .tripSplitCard()
            }
        }
    }
}

private struct TripSummaryEmptyRow: View {
    let title: LocalizedStringKey
    let systemImage: String
    var tint: Color = .secondary

    var body: some View {
        Label(title, systemImage: systemImage)
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .tripSplitCard()
    }
}

private struct TripManagementLinks: View {
    let trip: Trip
    let dependencies: AppDependencies

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Manage trip", systemImage: "slider.horizontal.3")
                .font(.headline)

            VStack(spacing: 0) {
                NavigationLink {
                    ParticipantListView(
                        tripId: trip.id,
                        dependencies: dependencies
                    )
                } label: {
                    managementRow(
                        title: "Participants",
                        systemImage: "person.2.fill",
                        accessibilityIdentifier: "trip.detail.participants"
                    )
                }

                Divider()

                NavigationLink {
                    ExpenseListView(
                        tripId: trip.id,
                        dependencies: dependencies
                    )
                } label: {
                    managementRow(
                        title: "Expenses",
                        systemImage: "creditcard.fill",
                        accessibilityIdentifier: "trip.detail.expenses"
                    )
                }

                Divider()

                NavigationLink {
                    BalanceView(
                        tripId: trip.id,
                        dependencies: dependencies
                    )
                } label: {
                    managementRow(
                        title: "Balances",
                        systemImage: "arrow.left.arrow.right",
                        accessibilityIdentifier: "trip.detail.balances"
                    )
                }
            }
            .padding(.horizontal, 16)
            .tripSplitCard()
        }
    }

    private func managementRow(
        title: LocalizedStringKey,
        systemImage: String,
        accessibilityIdentifier: String
    ) -> some View {
        Label(title, systemImage: systemImage)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 14)
            .accessibilityIdentifier(accessibilityIdentifier)
    }
}

#Preview("Trip details") {
    NavigationStack {
        TripDetailView(
            trip: PreviewData.Trips.sanAndres,
            dependencies: AppDependencies(
                tripRepository: MockTripRepository(
                    trips: PreviewData.Trips.all
                ),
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
