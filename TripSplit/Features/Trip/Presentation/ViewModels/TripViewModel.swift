import Foundation
import Observation

@Observable
final class TripViewModel {
    private let useCase: any TripUseCaseProtocol

    private(set) var state: LoadState<[Trip]> = .idle
    private(set) var participantCounts: [UUID: Int] = [:]
    private(set) var isSaving = false

    /// One-shot alert message for load, save and delete failures.
    var errorMessage: String?

    var trips: [Trip] {
        state.value ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    init(useCase: any TripUseCaseProtocol) {
        self.useCase = useCase
    }

    func loadTrips() async {
        await fetchTrips(showLoading: true)
    }

    func refreshTrips() async {
        await fetchTrips(showLoading: false)
    }

    func participantCount(for tripId: UUID) -> Int {
        participantCounts[tripId, default: 0]
    }

    func formattedDateRange(for trip: Trip) -> String {
        let format = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return "\(trip.startDate.formatted(format)) – \(trip.endDate.formatted(format))"
    }

    func createTrip(_ trip: Trip) async -> Bool {
        await save(trip)
    }

    func updateTrip(_ trip: Trip) async -> Bool {
        await save(trip)
    }

    func deleteTrip(_ trip: Trip) async {
        do {
            try await useCase.deleteTrip(id: trip.id)
            state = .loaded(trips.filter { $0.id != trip.id })
            participantCounts[trip.id] = nil
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsDelete
            )
        }
    }

    private func fetchTrips(showLoading: Bool) async {
        let previousState = state
        if showLoading {
            state = .loading
        }
        errorMessage = nil

        do {
            let loadedTrips = try await useCase.fetchTrips()
            participantCounts = try await useCase.fetchParticipantCounts(
                for: Set(loadedTrips.map(\.id))
            )
            state = .loaded(loadedTrips)
        } catch is CancellationError {
            state = previousState
            return
        } catch {
            // A failed silent refresh keeps the trips already on screen.
            state = showLoading ? .failed(AppError.from(error)) : previousState
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsLoad
            )
        }
    }

    private func save(_ trip: Trip) async -> Bool {
        guard !isSaving else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            try await useCase.saveTrip(trip)
            await fetchTrips(showLoading: false)
            return true
        } catch is CancellationError {
            return false
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsSave
            )
            return false
        }
    }
}
