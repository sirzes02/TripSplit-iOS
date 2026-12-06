import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("DebtSummary")
struct DebtSummaryTests {
    // MARK: - init(debt:participantNames:)

    @Test("Init Resolves Participant Names")
    func init_resolvesParticipantNames() {
        let debt = Debt(
            debtorId: TestData.participant.id,
            creditorId: TestData.anotherParticipant.id,
            amountCents: 5000,
            currencyCode: "COP"
        )
        let names = [
            TestData.participant.id: TestData.participant.name,
            TestData.anotherParticipant.id: TestData.anotherParticipant.name
        ]

        let summary = DebtSummary(debt: debt, participantNames: names)

        #expect(summary.debtorName == TestData.participant.name)
        #expect(summary.creditorName == TestData.anotherParticipant.name)
        #expect(summary.amountCents == 5000)
        #expect(summary.currencyCode == "COP")
    }

    @Test("Init Uses Unknown Participant When Name Is Missing")
    func init_usesUnknownParticipantWhenNameIsMissing() {
        let debt = Debt(
            debtorId: UUID(),
            creditorId: TestData.participant.id,
            amountCents: 5000,
            currencyCode: "COP"
        )

        let summary = DebtSummary(
            debt: debt,
            participantNames: [TestData.participant.id: TestData.participant.name]
        )

        #expect(summary.debtorName == String(localized: AppStrings.balancesUnknownParticipant))
        #expect(summary.creditorName == TestData.participant.name)
    }
}
