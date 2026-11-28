import Foundation

/// Форматирование чисел и дат (русская локаль, спека §8).
enum Formatters {

    static let dayDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        f.locale = Locale(identifier: "ru_RU")
        return f
    }()

    static let weekdayDate: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, d MMM"
        f.locale = Locale(identifier: "ru_RU")
        return f
    }()

    static let time: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.locale = Locale(identifier: "ru_RU")
        return f
    }()

    static func kg(_ value: Double) -> String {
        String(format: "%.1f кг", value).replacingOccurrences(of: ".", with: ",")
    }

    static func cm(_ value: Double) -> String {
        String(format: "%.0f см", value)
    }

    static func kcal(_ value: Double) -> String {
        "\(Int(value.rounded())) ккал"
    }

    static func grams(_ value: Double) -> String {
        value == value.rounded() ? "\(Int(value)) г" : String(format: "%.0f г", value)
    }

    /// Длительность в секундах -> «1 ч 24 мин» / «37 мин» / «45 с».
    static func duration(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        if total >= 3600 {
            return "\(total / 3600) ч \((total % 3600) / 60) мин"
        }
        if total >= 60 {
            return "\(total / 60) мин"
        }
        return "\(total) с"
    }
}
