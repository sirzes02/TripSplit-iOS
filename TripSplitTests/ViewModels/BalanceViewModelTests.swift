import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("BalanceViewModel")
struct BalanceViewModelTests {
    // MARK: - SUT Factory

    private func makeSUT(
        settlementRepository: SettlementRepositorySpy = SettlementRepositorySpy()
    ) -> BalanceViewModel {
        let expenseRepository = MockExpenseRepository(expenses: [TestData.expense])
        let participantRepository = MockParticipantRepository(
            participants: [TestData.participant, TestData.anotherParticipant],
            tripId: TestData.trip.id
        )

        return BalanceViewModel(
            tripId: TestData.trip.id,
            useCase: DefaultBalanceUseCase(
                expenseRepository: expenseRepository,
                settlementRepository: settlementRepository
            ),
            participantUseCase: DefaultParticipantUseCase(repository: participantRepository),
            settlementUseCase: DefaultSettlementUseCase(repository: settlementRepository)
        )
    }

    // MARK: - load

    @Test("Load Resolves Participant Names")
    func load_resolvesParticipantNames() async {
        let sut = makeSUT()

        await sut.load()

        #expect(sut.debts.count == 1)
        #expect(sut.debts.first?.debtorName == TestData.anotherParticipant.name)
        #expect(sut.debts.first?.creditorName == TestData.participant.name)
        #expect(sut.debts.first?.amountCents == 6000)
    }

    // MARK: - settle

    @Test("Settle Records Settlement And Clears Debt")
    func settle_recordsSettlementAndClearsDebt() async throws {
        let settlementRepository = SettlementRepositorySpy()
        let sut = makeSUT(settlementRepository: settlementRepository)
        await sut.load()
        let debt = try #require(sut.debts.first)

        await sut.settle(debt)

        #expect(settlementRepository.saveCallCount == 1)
        #expect(settlementRepository.settlements.first?.fromParticipantId == TestData.anotherParticipant.id)
        #expect(settlementRepository.settlements.first?.toParticipantId == TestData.participant.id)
        #expect(settlementRepository.settlements.first?.amountCents == 6000)
        #expect(sut.debts.isEmpty)
        #expect(sut.errorMessage == nil)
    }

    @Test("Settle When Save Fails Sets Error Message")
    func settle_whenSaveFails_setsErrorMessage() async throws {
        let settlementRepository = SettlementRepositorySpy()
        settlementRepository.saveError = MockRepositoryError.saveFailed
        let sut = makeSUT(settlementRepository: settlementRepository)
        await sut.load()
        let debt = try #require(sut.debts.first)

        await sut.settle(debt)

        #expect(sut.errorMessage == String(localized: AppStrings.settlementsSaveError))
        #expect(sut.debts.count == 1)
    }
}
