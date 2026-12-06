import Foundation

nonisolated enum AppStrings {
    // MARK: - Factory

    private static func resource(
        _ key: StaticString,
        defaultValue: String.LocalizationValue
    ) -> LocalizedStringResource {
        LocalizedStringResource(key, defaultValue: defaultValue)
    }

    // MARK: - Welcome

    static let welcomeTagline = resource("welcome.tagline", defaultValue: "Travel, share,\nand split expenses")
    static let welcomeStart = resource("welcome.start", defaultValue: "Get started")
    static let welcomeSignIn = resource("welcome.signIn", defaultValue: "Sign in")
    static let welcomeSignInDisabledHint = resource(
        "welcome.signIn.disabledHint",
        defaultValue: "Sign in is not available yet"
    )

    // MARK: - General

    static let generalAccept = resource("general.alert.accept", defaultValue: "Accept")
    static let generalCancel = resource("general.alert.cancel", defaultValue: "Cancel")
    static let generalDelete = resource("general.alert.delete", defaultValue: "Delete")
    static let generalSave = resource("general.alert.save", defaultValue: "Save")
    static let errorTitle = resource("errors.title", defaultValue: "Error")

    // MARK: - Trips

    static let tripsLoading = resource("trips.list.loading", defaultValue: "Loading trips...")
    static let tripsTitle = resource("trips.list.title", defaultValue: "My Trips")
    static let tripsEmptyTitle = resource("trips.list.empty.title", defaultValue: "You do not have trips yet")
    static let tripsEmptyDescription = resource(
        "trips.list.empty.description",
        defaultValue: "Create a trip and start organizing expenses with your friends."
    )
    static let tripsEmptyCreate = resource("trips.list.empty.create", defaultValue: "Create my first trip")
    static let tripsDeleteConfirmationTitle = resource("trips.delete.confirmation.title", defaultValue: "Delete trip?")
    static let tripsDeleteConfirmationMessage = resource(
        "trips.delete.confirmation.message",
        defaultValue: "This trip and its associated information will be removed."
    )
    static let tripsEditTitle = resource("trips.edit.title", defaultValue: "Edit Trip")
    static let tripsCreateTitle = resource("trips.create.title", defaultValue: "New trip")
    static let tripsInformation = resource("trips.create.tripInformation", defaultValue: "Trip information")
    static let tripsName = resource("trips.create.tripName", defaultValue: "Trip’s Name")
    static let tripsDestination = resource("trips.create.tripDestination", defaultValue: "Destination")
    static let tripsDates = resource("trips.create.tripDates", defaultValue: "Trip dates")
    static let tripsStartDate = resource("trips.create.startDateTrip", defaultValue: "Start date")
    static let tripsEndDate = resource("trips.create.endDateTrip", defaultValue: "End date")

    // MARK: - Participants

    static let participantsLoading = resource("participants.list.loading", defaultValue: "Loading participants...")
    static let participantsTitle = resource("participants.list.title", defaultValue: "Participants")
    static let participantsEmptyTitle = resource("participants.list.empty.title", defaultValue: "No participants yet")
    static let participantsEmptyDescription = resource(
        "participants.list.empty.description",
        defaultValue: "Add the people who are going on this trip."
    )
    static let participantsEmptyAdd = resource("participants.list.empty.add", defaultValue: "Add a participant")
    static let participantsDeleteTitle = resource(
        "participants.delete.confirmation.title",
        defaultValue: "Delete participant?"
    )
    static let participantsDeleteMessage = resource(
        "participants.delete.confirmation.message",
        defaultValue: "This participant will be removed from the trip."
    )
    static let participantsDeleteHasFinancialDataError = resource(
        "participants.delete.financialDataError",
        defaultValue: "This participant cannot be deleted while they are used by an expense or settlement."
    )
    static let participantsInformation = resource(
        "participants.form.information",
        defaultValue: "Participant information"
    )
    static let participantName = resource("participants.for.name", defaultValue: "Name")
    static let participantEmail = resource("participants.for.email", defaultValue: "Email (optional)")
    static let participantEditTitle = resource("participants.form.editTitle", defaultValue: "Edit Participant")
    static let participantCreateTitle = resource("participants.form.createTitle", defaultValue: "New Participant")

    // MARK: - Expenses

    static let expensesLoading = resource("expenses.list.loading", defaultValue: "Loading expenses…")
    static let expensesTitle = resource("expenses.list.open", defaultValue: "Expenses")
    static let expensesAdd = resource("expenses.form.add", defaultValue: "Add expense")
    static let expensesUnknownPayer = resource("expenses.list.unknownPayer", defaultValue: "Unknown participant")
    static let expensesEmptyTitle = resource("expenses.list.empty.title", defaultValue: "No expenses yet")
    static let expensesEmptyDescription = resource(
        "expenses.list.empty.description",
        defaultValue: "Record the costs for this trip and split them with everyone."
    )
    static let expensesDeleteTitle = resource("expenses.delete.confirmation.title", defaultValue: "Delete expense?")
    static let expensesDeleteMessage = resource(
        "expenses.delete.confirmation.message",
        defaultValue: "This expense and its receipt photo will be deleted."
    )

    // MARK: - Expense Form

    static let expenseDescriptionSection = resource("expenses.form.descriptionSection", defaultValue: "Description")
    static let expenseDescriptionPlaceholder = resource(
        "expenses.form.descriptionPlaceholder",
        defaultValue: "What was this expense for?"
    )
    static let expenseAmount = resource("expenses.form.amount", defaultValue: "Amount")
    static let expenseCurrency = resource("expenses.form.currency", defaultValue: "Currency")
    static let expenseWhen = resource("expenses.form.when", defaultValue: "Date")
    static let expenseDateTime = resource("expenses.form.dateTime", defaultValue: "When")
    static let expensePayer = resource("expenses.form.payer", defaultValue: "Paid by")
    static let expenseNoParticipants = resource(
        "expenses.form.noParticipants",
        defaultValue: "Add participants before recording an expense."
    )
    static let expenseTitle = resource("expenses.form.title", defaultValue: "New expense")
    static let expenseEditTitle = resource("expenses.form.editTitle", defaultValue: "Edit expense")
    static let expenseSplitBetween = resource("expenses.form.splitBetween", defaultValue: "Split between")
    static let expenseCustomSplit = resource("expenses.form.customSplit", defaultValue: "Custom split")
    static let expenseCustomSplitHint = resource(
        "expenses.form.customSplitHint",
        defaultValue: "The percentages must add up to one hundred percent."
    )
    static let expenseSplitMode = resource("expenses.form.splitMode", defaultValue: "Split method")
    static let expenseReceipt = resource("expenses.form.receipt", defaultValue: "Receipt")
    static let expenseRemoveReceipt = resource("expenses.form.removeReceipt", defaultValue: "Remove receipt")
    static let expenseAddReceipt = resource("expenses.form.addReceipt", defaultValue: "Add receipt")

    // MARK: - Balances

    static let balancesTitle = resource("balances.title", defaultValue: "Balances")
    static let balancesEmptyTitle = resource("balances.empty.title", defaultValue: "All settled")
    static let balancesEmptyDescription = resource(
        "balances.empty.description",
        defaultValue: "There are no outstanding debts."
    )
    static let balancesUnknownParticipant = resource("balances.unknownParticipant", defaultValue: "Unknown participant")
    static let balancesMarkAsPaid = resource("balances.markAsPaid", defaultValue: "Mark as paid")
    static let balancesMarkAsPaidTitle = resource("balances.markAsPaid.title", defaultValue: "Mark this debt as paid?")
    static let balancesMarkAsPaidMessage = resource(
        "balances.markAsPaid.message",
        defaultValue: "A payment will be recorded and balances will update."
    )

    static func balancesDebtDescription(debtor: String, creditor: String) -> LocalizedStringResource {
        LocalizedStringResource("balances.debt.description", defaultValue: "\(debtor) owes \(creditor)")
    }

    // MARK: - Trip Summary

    static let tripActionsAddExpense = resource("trip.actions.addExpense", defaultValue: "Add expense")
    static let tripActionsAddParticipant = resource("trip.actions.addParticipant", defaultValue: "Add a participant")
    static let tripSummaryOverview = resource("trip.summary.overview", defaultValue: "Trip overview")
    static let tripSummaryParticipants = resource("trip.summary.participants", defaultValue: "Participants")
    static let tripSummaryTotalSpent = resource("trip.summary.totalSpent", defaultValue: "Total spent")
    static let tripSummaryNoExpenses = resource("trip.summary.noExpenses", defaultValue: "No expenses yet")
    static let tripSummaryRecentExpenses = resource("trip.summary.recentExpenses", defaultValue: "Recent expenses")
    static let tripSummaryBalances = resource("trip.summary.balances", defaultValue: "Balances")
    static let tripSummaryAllSettled = resource("trip.summary.allSettled", defaultValue: "All settled")
    static let tripSummaryManageTrip = resource("trip.summary.manageTrip", defaultValue: "Manage trip")
    static let tripSummaryExpenses = resource("trip.summary.expenses", defaultValue: "Expenses")

    // MARK: - Errors

    static let tripsLoadError = resource("trips.error.load", defaultValue: "Unable to load trips.")
    static let tripsSaveError = resource("trips.error.save", defaultValue: "Unable to save the trip.")
    static let tripsDeleteError = resource("trips.error.delete", defaultValue: "Unable to delete the trip.")
    static let participantsLoadError = resource("participants.error.load", defaultValue: "Unable to load participants.")
    static let participantsSaveError = resource(
        "participants.error.save",
        defaultValue: "Unable to save the participant."
    )
    static let participantsDeleteError = resource(
        "participants.error.delete",
        defaultValue: "Unable to delete the participant."
    )
    static let expensesLoadError = resource("expenses.error.load", defaultValue: "Unable to load expenses.")
    static let expensesSaveError = resource("expenses.error.save", defaultValue: "Unable to save the expense.")
    static let expensesDeleteError = resource("expenses.error.delete", defaultValue: "Unable to delete the expense.")
    static let balancesLoadError = resource("balances.error.load", defaultValue: "Unable to load balances.")
    static let settlementsSaveError = resource("settlements.error.save", defaultValue: "Unable to record the payment.")
    static let persistenceError = resource("errors.persistence", defaultValue: "Unable to access local data.")
    static let genericError = resource("errors.generic", defaultValue: "An unexpected error occurred.")

    // MARK: - Startup

    static let startupLoading = resource("startup.loading", defaultValue: "Starting TripSplit")
    static let startupFailureTitle = resource("startup.failure.title", defaultValue: "Unable to start TripSplit")
    static let startupFailureMessage = resource(
        "startup.failure.message",
        defaultValue: "Your local data is temporarily unavailable. Try again."
    )
    static let startupRetry = resource("startup.retry", defaultValue: "Try again")

    // MARK: - Validation

    static let invalidReceipt = resource(
        "expenses.error.invalidReceipt",
        defaultValue: "The receipt image could not be read."
    )
    static let selectSplit = resource("expenses.error.selectSplit", defaultValue: "Select who will share the expense.")
    static let descriptionRequired = resource(
        "expenses.error.description",
        defaultValue: "Enter a description for the expense."
    )
    static let amountRequired = resource("expenses.error.amount", defaultValue: "Enter an amount greater than zero.")
    static let currencyRequired = resource(
        "expenses.error.currency",
        defaultValue: "Enter a three-letter currency code, such as COP."
    )
    static let payerRequired = resource("expenses.error.payer", defaultValue: "Select who paid for the expense.")
    static let invalidShares = resource(
        "expenses.error.invalidShares",
        defaultValue: "The percentages must add up to one hundred percent."
    )
}
