import Foundation

extension Date {
    func formattedDate() -> String {
        formatted(date: .abbreviated, time: .omitted)
    }
}
