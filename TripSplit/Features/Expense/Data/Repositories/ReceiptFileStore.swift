//
//  ReceiptFileStore.swift
//  TripSplit
//
//  Created by Santiago Varela on 1/12/26.
//

import Foundation

protocol ReceiptFileStore {
    func save(_ data: Data, id: UUID) throws
    func load(id: UUID) throws -> Data
    func delete(id: UUID) throws
    func removeOrphanedFiles(excluding ids: Set<UUID>) throws
}

struct LocalReceiptFileStore: ReceiptFileStore {
    private let fileManager = FileManager.default

    private var receiptsDirectory: URL {
        get throws {
            let documents = try fileManager.url(
                for: .documentDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )

            let directory = documents.appendingPathComponent("Receipts", isDirectory: true)

            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)

            return directory
        }
    }

    func save(_ data: Data, id: UUID) throws {
        try data.write(to: fileURL(id: id), options: .atomic)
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
        let directory = try receiptsDirectory
        let files = try fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )

        for file in files where file.pathExtension.lowercased() == "jpg" {
            let fileId = UUID(uuidString: file.deletingPathExtension().lastPathComponent)
            if let fileId, !ids.contains(fileId) {
                try fileManager.removeItem(at: file)
            }
        }
    }

    private func fileURL(id: UUID) throws -> URL {
        try receiptsDirectory
            .appendingPathComponent(id.uuidString)
            .appendingPathExtension("jpg")
    }
}
