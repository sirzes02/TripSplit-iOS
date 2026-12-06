import Foundation

/// Locale-aware parsing and formatting for the expense form inputs.
enum ExpenseFormFormatter {
    static let fullShareBasisPoints = 10000

    // MARK: - Amounts

    static func amountText(fromCents cents: Int?) -> String {
        guard let cents else { return "" }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = .current
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        return formatter.string(
            from: NSNumber(value: Double(cents) / 100)
        ) ?? ""
    }

    /// Regroups the integer part and keeps at most two fraction digits while typing.
    static func formattedAmountText(_ text: String) -> String {
        let locale = Locale.current
        let groupingSeparator = locale.groupingSeparator ?? "."
        let decimalSeparator = locale.decimalSeparator ?? ","
        let ungroupedText = text.replacingOccurrences(
            of: groupingSeparator,
            with: ""
        )
        let components = ungroupedText.split(
            separator: Character(decimalSeparator),
            maxSplits: 1,
            omittingEmptySubsequences: false
        )
        let integerDigits = components.first?.compactMap(\.wholeNumberValue) ?? []
        guard !integerDigits.isEmpty else {
            return ""
        }

        let integerValue = integerDigits.reduce(into: 0) { result, digit in
            result = min(result * 10 + digit, Int.max)
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = locale
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0

        let groupedInteger = formatter.string(
            from: NSNumber(value: integerValue)
        ) ?? String(integerValue)

        guard components.count == 2 else {
            return groupedInteger
        }

        let fractionDigits = components[1]
            .compactMap(\.wholeNumberValue)
            .prefix(2)
            .map(String.init)
            .joined()

        return groupedInteger + decimalSeparator + fractionDigits
    }

    static func amountInCents(from text: String) -> Int? {
        let locale = Locale.current
        let groupingSeparator = locale.groupingSeparator ?? "."
        let decimalSeparator = locale.decimalSeparator ?? ","

        let normalized = text
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")

        guard
            let amount = Decimal(
                string: normalized,
                locale: Locale(identifier: "en_US_POSIX")
            ),
            amount > 0
        else {
            return nil
        }

        var cents = amount * 100
        var roundedCents = Decimal()
        NSDecimalRound(&roundedCents, &cents, 0, .plain)

        let result = NSDecimalNumber(decimal: roundedCents).intValue
        return result > 0 ? result : nil
    }

    // MARK: - Shares

    static func percentageText(from basisPoints: Int) -> String {
        String(format: "%.2f", Double(basisPoints) / 100)
    }

    static func basisPoints(from percentageText: String) -> Int? {
        let normalized = percentageText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value >= 0 else { return nil }
        return Int((value * 100).rounded())
    }

    /// Splits 100% across `count` participants, giving the remainder to the first ones.
    static func equalBasisPoints(count: Int) -> [Int] {
        guard count > 0 else { return [] }

        let base = fullShareBasisPoints / count
        let remainder = fullShareBasisPoints % count
        return (0 ..< count).map { base + ($0 < remainder ? 1 : 0) }
    }
}
