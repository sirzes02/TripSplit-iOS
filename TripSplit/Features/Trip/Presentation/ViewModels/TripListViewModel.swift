import Foundation
import Observation

@Observable
final class TripListViewModel {
    // MARK: - Dependencies

    private let useCase: any TripUseCaseProtocol

    // MARK: - State

    private(set) var state: LoadState<[Trip]> = .idle
    private(set) var participantCounts: [UUID: Int] = [:]

    /// One-shot alert message for load and delete failures.
    var errorMessage: String?

    var trips: [Trip] {
        state.value ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    // MARK: - Init

    init(useCase: any TripUseCaseProtocol) {
        self.useCase = useCase
    }

    // MARK: - Actions

    func load() async {
        await fetchTrips(showLoading: true)
    }

    func refresh() async {
        await fetchTrips(showLoading: false)
    }

    func delete(_ trip: Trip) async {
        errorMessage = nil

        do {
            try await useCase.deleteTrip(id: trip.id)
            state = .loaded(trips.filter { $0.id != trip.id })
            participantCounts[trip.id] = nil
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsDelete
            )
        }
    }

    // MARK: - Formatting

    func participantCount(for tripId: UUID) -> Int {
        participantCounts[tripId, default: 0]
    }

    func formattedDateRange(for trip: Trip) -> String {
        let format = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return "\(trip.startDate.formatted(format)) – \(trip.endDate.formatted(format))"
    }

    // MARK: - Private Methods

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
        } catch {
            // A failed silent refresh keeps the trips already on screen.
            state = showLoading ? .failed(AppError.from(error)) : previousState
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsLoad
            )
        }
    }
}
