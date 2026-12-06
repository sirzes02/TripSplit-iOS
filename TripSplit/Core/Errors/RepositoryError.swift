import Foundation

nonisolated enum RepositoryError: Error {
    case notFound
    case alreadyExists
    case operationFailed
    case invalidData
    case invalidReceiptImage
    case participantHasFinancialData
}
