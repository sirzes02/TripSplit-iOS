import Foundation
import Observation

@Observable
final class BalanceViewModel {
    // MARK: - Dependencies

    private let tripId: UUID
    private let useCase: any BalanceUseCaseProtocol
    private let participantUseCase: any ParticipantUseCaseProtocol
    private let settlementUseCase: any SettlementUseCaseProtocol

    // MARK: - State

    private(set) var state: LoadState<[DebtSummary]> = .idle

    /// One-shot alert message for load failures.
    var errorMessage: String?

    var debts: [DebtSummary] {
        state.value ?? []
    }

    var isLoading: Bool {
        state.isLoading
    }

    // MARK: - Init

    init(
        tripId: UUID,
        useCase: any BalanceUseCaseProtocol,
        participantUseCase: any ParticipantUseCaseProtocol,
        settlementUseCase: any SettlementUseCaseProtocol
    ) {
        self.tripId = tripId
        self.useCase = useCase
        self.participantUseCase = participantUseCase
        self.settlementUseCase = settlementUseCase
    }

    // MARK: - Actions

    func load() async {
        state = .loading
        errorMessage = nil

        do {
            let debts = try await useCase.calculateBalances(for: tripId)
            let participants = try await participantUseCase.fetchParticipants(tripId: tripId)
            let names = Dictionary(uniqueKeysWithValues: participants.map { ($0.id, $0.name) })
            state = .loaded(debts.map { DebtSummary(debt: $0, participantNames: names) })
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(AppError.from(error))
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .balancesLoad
            )
        }
    }

    /// Records a full payment of the debt and reloads the balances.
    func settle(_ summary: DebtSummary) async {
        let settlement = Settlement(
            tripId: tripId,
            fromParticipantId: summary.debt.debtorId,
            toParticipantId: summary.debt.creditorId,
            amountCents: summary.debt.amountCents,
            currencyCode: summary.debt.currencyCode
        )

        do {
            try await settlementUseCase.saveSettlement(settlement)
            await load()
        } catch is CancellationError {
            return
        } catch {
            errorMessage = AppErrorMessage.userMessage(
                for: error,
                key: .settlementsSave
            )
        }
    }
}
