import Foundation
import Observation

@Observable
final class TripFormViewModel {
    // MARK: - Dependencies

    private let useCase: any TripUseCaseProtocol
    private let existingTrip: Trip?

    // MARK: - State

    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date

    private(set) var isSaving = false
    var errorMessage: String?

    var isEditing: Bool {
        existingTrip != nil
    }

    var canSave: Bool {
        !trimmedName.isEmpty && !trimmedDestination.isEmpty && endDate >= startDate && !isSaving
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedDestination: String {
        destination.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Init

    init(useCase: any TripUseCaseProtocol, trip: Trip? = nil) {
        self.useCase = useCase
        existingTrip = trip
        name = trip?.name ?? ""
        destination = trip?.destination ?? ""
        startDate = trip?.startDate ?? .now
        endDate = trip?.endDate ?? .now
    }

    // MARK: - Actions

    /// Returns the saved trip, or nil when validation or persistence fails.
    func save() async -> Trip? {
        guard canSave else { return nil }

        isSaving = true
        defer { isSaving = false }

        errorMessage = nil

        let trip = Trip(
            id: existingTrip?.id ?? UUID(),
            name: trimmedName,
            destination: trimmedDestination,
            startDate: startDate,
            endDate: endDate,
            createdAt: existingTrip?.createdAt ?? .now
        )

        do {
            try await useCase.saveTrip(trip)
            return trip
        } catch is CancellationError {
            return nil
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsSave
            )
            return nil
        }
    }
}
