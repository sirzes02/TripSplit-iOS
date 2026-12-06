import Foundation

struct LocalReceiptFileStore: ReceiptFileStoreProtocol {
    // MARK: - Dependencies

    private let fileManager: FileManager
    private let baseDirectory: URL

    // MARK: - Init

    init(
        baseDirectory: URL = .applicationSupportDirectory,
        fileManager: FileManager = .default
    ) {
        self.baseDirectory = baseDirectory
        self.fileManager = fileManager
    }

    // MARK: - ReceiptFileStoreProtocol

    func save(_ data: Data, id: UUID) throws {
        try data.write(to: fileURL(id: id), options: [.atomic, .completeFileProtection])
    }

    func load(id: UUID) throws -> Data {
        try Data(contentsOf: fileURL(id: id))
    }

    func delete(id: UUID) throws {
        let url = try fileURL(id: id)

        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }

    func removeOrphanedFiles(excluding ids: Set<UUID>) throws {
        let files = try fileManager.contentsOfDirectory(
            at: receiptsDirectory(),
            includingPropertiesForKeys: nil
        )

        for file in files where file.pathExtension.lowercased() == "jpg" {
            let fileId = UUID(uuidString: file.deletingPathExtension().lastPathComponent)
            if let fileId, !ids.contains(fileId) {
                try fileManager.removeItem(at: file)
            }
        }
    }

    // MARK: - Private Methods

    private func receiptsDirectory() throws -> URL {
        let directory = baseDirectory.appendingPathComponent("Receipts", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func fileURL(id: UUID) throws -> URL {
        try receiptsDirectory()
            .appendingPathComponent(id.uuidString)
            .appendingPathExtension("jpg")
    }
}
