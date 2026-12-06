import SwiftUI

struct TripManagementLinks: View {
    // MARK: - Properties

    let trip: Trip

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(AppStrings.tripSummaryManageTrip, systemImage: "slider.horizontal.3")
                .font(.headline)

            VStack(spacing: 0) {
                NavigationLink(value: AppRoute.participants(tripId: trip.id)) {
                    managementRow(
                        title: AppStrings.tripSummaryParticipants,
                        systemImage: "person.2.fill",
                        accessibilityIdentifier: "trip.detail.participants"
                    )
                }

                Divider()

                NavigationLink(value: AppRoute.expenses(tripId: trip.id)) {
                    managementRow(
                        title: AppStrings.tripSummaryExpenses,
                        systemImage: "creditcard.fill",
                        accessibilityIdentifier: "trip.detail.expenses"
                    )
                }

                Divider()

                NavigationLink(value: AppRoute.balances(tripId: trip.id)) {
                    managementRow(
                        title: AppStrings.balancesTitle,
                        systemImage: "arrow.left.arrow.right",
                        accessibilityIdentifier: "trip.detail.balances"
                    )
                }
            }
            .padding(.horizontal, 16)
            .tripSplitCard()
        }
    }

    // MARK: - Subviews

    private func managementRow(
        title: LocalizedStringResource,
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

// MARK: - Previews

#Preview("Trip management links") {
    NavigationStack {
        TripManagementLinks(trip: PreviewData.Trips.sanAndres)
            .padding()
    }
}
