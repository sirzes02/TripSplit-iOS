import Foundation
import Testing
@testable import TripSplit

@MainActor
@Suite("LocalReceiptFileStore")
struct LocalReceiptFileStoreTests {
    // MARK: - SUT Factory

    private func makeSUT() -> (sut: LocalReceiptFileStore, directory: URL) {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        return (LocalReceiptFileStore(baseDirectory: directory), directory)
    }

    // MARK: - save / load

    @Test("Save Then Load Returns Same Data")
    func save_thenLoad_returnsSameData() throws {
        let (sut, directory) = makeSUT()
        defer { try? FileManager.default.removeItem(at: directory) }
        let id = UUID()
        let data = Data([0x01, 0x02, 0x03])

        try sut.save(data, id: id)

        #expect(try sut.load(id: id) == data)
    }

    // MARK: - delete

    @Test("Delete Removes Saved File")
    func delete_removesSavedFile() throws {
        let (sut, directory) = makeSUT()
        defer { try? FileManager.default.removeItem(at: directory) }
        let id = UUID()
        try sut.save(Data([0x01]), id: id)

        try sut.delete(id: id)

        #expect(throws: (any Error).self) {
            try sut.load(id: id)
        }
    }

    @Test("Delete Missing File Does Not Throw")
    func delete_missingFile_doesNotThrow() throws {
        let (sut, directory) = makeSUT()
        defer { try? FileManager.default.removeItem(at: directory) }

        try sut.delete(id: UUID())
    }

    // MARK: - removeOrphanedFiles

    @Test("Remove Orphaned Files Keeps Only Referenced Ids")
    func removeOrphanedFiles_keepsOnlyReferencedIds() throws {
        let (sut, directory) = makeSUT()
        defer { try? FileManager.default.removeItem(at: directory) }
        let keptId = UUID()
        let orphanId = UUID()
        try sut.save(Data([0x01]), id: keptId)
        try sut.save(Data([0x02]), id: orphanId)

        try sut.removeOrphanedFiles(excluding: [keptId])

        #expect(try sut.load(id: keptId) == Data([0x01]))
        #expect(throws: (any Error).self) {
            try sut.load(id: orphanId)
        }
    }
}
