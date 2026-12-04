import Foundation
import Observation

@MainActor
@Observable
final class TripViewModel {
    private let useCase: any TripUseCaseProtocol

    private(set) var trips: [Trip] = []
    private(set) var state: LoadState<[Trip]> = .idle
    private(set) var participantCounts: [UUID: Int] = [:]
    private(set) var isLoading = false
    private(set) var isSaving = false

    var errorMessage: String?

    init(
        repository: any TripRepositoryProtocol,
        participantRepository: (any ParticipantRepositoryProtocol)? = nil,
        useCase: (any TripUseCaseProtocol)? = nil
    ) {
        self.useCase = useCase ?? DefaultTripUseCase(
            tripRepository: repository,
            participantRepository: participantRepository ?? EmptyParticipantRepository()
        )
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
            trips.removeAll { $0.id == trip.id }
            participantCounts[trip.id] = nil
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .tripsDelete
            )
        }
    }

    private func fetchTrips(showLoading: Bool) async {
        if showLoading {
            isLoading = true
        }
        state = .loading
        defer {
            if showLoading {
                isLoading = false
            }
        }

        errorMessage = nil

        do {
            trips = try await useCase.fetchTrips()
            participantCounts = try await useCase.fetchParticipantCounts(
                for: Set(trips.map(\.id))
            )
            state = .loaded(trips)
        } catch is CancellationError {
            return
        } catch {
            state = .failed(AppError.from(error))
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

@MainActor
private final class EmptyParticipantRepository: ParticipantRepositoryProtocol {
    func fetchParticipants(tripId _: UUID) async throws -> [Participant] {
        []
    }

    func fetchParticipantCounts(for tripIds: Set<UUID>) async throws -> [UUID: Int] {
        Dictionary(uniqueKeysWithValues: tripIds.map { ($0, 0) })
    }

    func addParticipant(_: Participant, to _: UUID) async throws {}

    func updateParticipant(_: Participant) async throws {}

    func deleteParticipant(id _: UUID) async throws {}
}
