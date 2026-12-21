import Foundation

struct DailyRecord: Codable, Identifiable, Equatable {
    var id: String { date }
    let date: String
    var keystrokes: Int
    var mouseClicks: Int
    var peakKPM: Int
}

struct DayBarItem: Identifiable {
    let id: String
    let label: String
    let keystrokes: Int
    let isToday: Bool
}

enum DateKeyFormatter {
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let shortLabelFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "E"
        return formatter
    }()

    static func string(from date: Date = Date()) -> String {
        dayFormatter.string(from: date)
    }

    static func last7Days(from history: [String: DailyRecord], now: Date = Date()) -> [DayBarItem] {
        let calendar = Calendar.current
        let todayString = string(from: now)

        return (0..<7).reversed().compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: now) else {
                return nil
            }
            let key = string(from: date)
            let count = history[key]?.keystrokes ?? 0
            let isToday = (key == todayString)
            let rawWeekday = shortLabelFormatter.string(from: date)
            let label = isToday ? "今天" : rawWeekday.replacingOccurrences(of: "周", with: "")
            return DayBarItem(id: key, label: label, keystrokes: count, isToday: isToday)
        }
    }
}
