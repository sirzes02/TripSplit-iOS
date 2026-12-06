//
//  RepositoryError.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

enum RepositoryError: Error {
    case notFound
    case alreadyExists
    case operationFailed
    case invalidData
    case invalidReceiptImage
    case participantHasFinancialData
}
