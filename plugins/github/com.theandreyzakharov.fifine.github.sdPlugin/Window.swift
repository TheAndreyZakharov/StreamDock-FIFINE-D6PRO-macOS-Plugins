import Foundation

/// GitHub's date strings and daily commit intervals are UTC, not the Mac's
/// daylight-saving clock. Column-major order: seven rows per week.
struct GitWindow {
    static var calendar: Calendar {
        var c = Calendar(identifier:.gregorian)
        c.timeZone = TimeZone(secondsFromGMT:0)!
        return c
    }
    let dates: [String?]
    let todayIndex: Int
    let weeks: Int

    init(today:Date = Date(), weeks:Int = 7, alignSunday:Bool = true) {
        let span = [4,7,8,12].contains(weeks) ? weeks : 7
        let calendar = Self.calendar
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier:"en_US_POSIX")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        let row = alignSunday ? calendar.component(.weekday,from:today)-1 : 6
        let offset = (span-1)*7 + row
        self.todayIndex = offset
        self.weeks = span
        self.dates = (0..<(span*7)).map { i in
            guard i <= offset, let date = calendar.date(byAdding:.day,value:i-offset,to:today) else { return nil }
            return formatter.string(from:date)
        }
    }

    func total(_ values: [String:Int]) -> Int? {
        var sum = 0
        for day in dates.compactMap({ $0 }) {
            guard let value = values[day], value >= 0 else { return nil }
            sum += value
        }
        return sum
    }
}
