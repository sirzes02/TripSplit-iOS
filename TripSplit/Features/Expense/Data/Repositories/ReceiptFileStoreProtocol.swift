import Foundation

protocol ReceiptFileStoreProtocol {
    func save(_ data: Data, id: UUID) throws
    func load(id: UUID) throws -> Data
    func delete(id: UUID) throws
    func removeOrphanedFiles(excluding ids: Set<UUID>) throws
}
