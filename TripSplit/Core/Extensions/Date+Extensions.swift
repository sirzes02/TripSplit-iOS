//
//  Date+Extensions.swift
//  TripSplit
//
//  Created by Santiago Varela on 15/11/26.
//

import Foundation

extension Date {
    func formattedDate() -> String {
        formatted(date: .abbreviated, time: .omitted)
    }
}
