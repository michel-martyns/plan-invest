import Foundation
import SwiftUI

// MARK: - Date Extensions

extension Date {
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var endOfDay: Date {
        Calendar.current.date(byAdding: DateComponents(day: 1, second: -1), to: startOfDay) ?? self
    }

    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    func adding(months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: self) ?? self
    }

    var relativeFormatted: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }

    var dayMonthFormatted: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "dd/MM"
        return formatter.string(from: self)
    }
}

// MARK: - Double Extensions

extension Double {
    var currencyFormatted: String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.numberStyle = .currency
        formatter.currencyCode = "BRL"
        return formatter.string(from: NSNumber(value: self)) ?? "R$ 0,00"
    }

    var percentFormatted: String {
        String(format: "%.2f%%", self)
    }

    var signedPercentFormatted: String {
        String(format: "%+.2f%%", self)
    }

    var compactFormatted: String {
        let absValue = abs(self)
        let sign = self < 0 ? "-" : ""

        if absValue >= 1_000_000_000 {
            return "\(sign)\(String(format: "%.1f", absValue / 1_000_000_000))B"
        } else if absValue >= 1_000_000 {
            return "\(sign)\(String(format: "%.1f", absValue / 1_000_000))M"
        } else if absValue >= 1_000 {
            return "\(sign)\(String(format: "%.1f", absValue / 1_000))K"
        } else {
            return String(format: "%.2f", self)
        }
    }

    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

// MARK: - String Extensions

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValidTicker: Bool {
        let pattern = "^[A-Z]{4}[0-9]{1,2}$"
        return range(of: pattern, options: .regularExpression) != nil
    }

    var brazilianTicker: String {
        let ticker = uppercased().trimmed
        return ticker.hasSuffix(".SA") ? ticker : "\(ticker).SA"
    }

    var withoutSuffix: String {
        replacingOccurrences(of: ".SA", with: "")
    }
}

// MARK: - Color Extensions

extension Color {
    static let positiveGreen = Color.green
    static let negativeRed = Color.red
    static let warningYellow = Color.yellow
    static let neutralBlue = Color.blue

    static func forChange(_ value: Double) -> Color {
        if value > 0 {
            return .positiveGreen
        } else if value < 0 {
            return .negativeRed
        } else {
            return .secondary
        }
    }

    static func forScore(_ score: Double) -> Color {
        if score >= 70 {
            return .positiveGreen
        } else if score >= 50 {
            return .warningYellow
        } else {
            return .negativeRed
        }
    }
}

// MARK: - View Extensions

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    func loadingOverlay(_ isLoading: Bool) -> some View {
        self.overlay {
            if isLoading {
                ZStack {
                    Color.black.opacity(0.1)
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.white)
                }
                .ignoresSafeArea()
            }
        }
    }

    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Collection Extensions

extension Collection {
    var isNotEmpty: Bool {
        !isEmpty
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

// MARK: - Optional Extensions

extension Optional where Wrapped == String {
    var orEmpty: String {
        self ?? ""
    }

    var isNilOrEmpty: Bool {
        self?.isEmpty ?? true
    }
}

extension Optional where Wrapped == Double {
    var orZero: Double {
        self ?? 0
    }

    var formattedOrNA: String {
        guard let value = self else { return "N/A" }
        return String(format: "%.2f", value)
    }
}

// MARK: - Binding Extensions

extension Binding {
    func onChange(_ handler: @escaping (Value) -> Void) -> Binding<Value> {
        Binding(
            get: { self.wrappedValue },
            set: { newValue in
                self.wrappedValue = newValue
                handler(newValue)
            }
        )
    }
}
