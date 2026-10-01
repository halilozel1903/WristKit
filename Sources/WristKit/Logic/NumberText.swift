import Foundation

/// Locale-independent number formatting, so the numerals are the same on every device and in tests.
enum NumberText {
    /// `value` rounded to `digits` decimals: `fixed(5.236, digits: 2)` is `"5.24"`. Non-finite values give `"0"`.
    static func fixed(_ value: Double, digits: Int) -> String {
        guard value.isFinite else { return "0" }
        let digits = min(max(digits, 0), 6)
        guard abs(value) < 1e12 else { return "\(Int(value.rounded()))" }
        let scale = Int(pow(10, Double(digits)))
        let scaled = Int((abs(value) * Double(scale)).rounded())
        let sign = value < 0 && scaled > 0 ? "-" : ""
        let whole = scaled / scale
        guard digits > 0 else { return "\(sign)\(whole)" }
        var decimals = String(scaled % scale)
        while decimals.count < digits {
            decimals = "0" + decimals
        }
        return "\(sign)\(whole).\(decimals)"
    }

    /// `value` with at least two digits: `"07"`.
    static func twoDigits(_ value: Int) -> String {
        value < 10 && value >= 0 ? "0\(value)" : "\(value)"
    }
}
