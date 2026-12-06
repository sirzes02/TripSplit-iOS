import Foundation

struct TripSummary {
    let participants: [Participant]
    let totalSpent: [TripSummaryTotal]
    let recentExpenses: [TripSummaryExpense]
    let debts: [DebtSummary]
}
