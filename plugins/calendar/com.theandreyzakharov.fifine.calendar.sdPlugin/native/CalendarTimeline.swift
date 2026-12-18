import Foundation

/// A shared, local wall-clock axis for the selected calendar days, even when the
/// elapsed lengths differ because of a time-zone transition. No event titles.
struct CalendarTimeline {
    struct Block {
        let start, end: Double  // Minutes on the 00:00–24:00 clock
        let color: String?
        let lane, lanes: Int
    }
    enum Range: String { case today, tomorrow, twoDays, week }
    struct Day {
        let date: Date?
        let allDay: [String?]
        let timed: [Block]
    }
    private struct Span {
        let start, end: Double
        let color: String?
    }
    let days: [Day]

    static func intervals(for range: Range, model: CalendarStats) -> [DateInterval?] {
        switch range {
        case .today: return [model.today]
        case .tomorrow: return [model.tomorrow]
        case .twoDays: return [model.today, model.tomorrow]
        case .week:
            let calendar = model.calendar
            let start = model.week(0)?.start
            return (0..<7).map { offset in
                start.flatMap { calendar.date(byAdding: .day, value: offset, to: $0) }
                    .flatMap { calendar.dateInterval(of: .day, for: $0) }
            }
        }
    }

    init(model: CalendarStats, range: Range = .twoDays) {
        let calendar = model.calendar

        func drawDay(_ day: DateInterval?) -> Day {
            guard let day else { return Day(date: nil, allDay: [], timed: []) }
            let rows = model.events(in: day, mode: "total")
            func minute(_ date: Date) -> Double {
                if date <= day.start { return 0 }
                if date >= day.end { return 1440 }
                let parts = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
                return Double((parts.hour ?? 0) * 60 + (parts.minute ?? 0)) +
                    (Double(parts.second ?? 0) + Double(parts.nanosecond ?? 0) / 1_000_000_000) / 60
            }
            var intervals: [Span] = []
            for event in rows where !event.allDay {
                let start = max(event.start, day.start)
                let end = min(event.end, day.end)
                let color = model.color(for: event)
                if end == start {
                    let mark = min(1439, minute(start))
                    intervals.append(Span(start: mark, end: mark + 1, color: color))
                    continue
                }
                var left = start
                // Split across a clock jump so missing spring times stay empty
                // and repeated fall times can appear alongside one another.
                while let transition = calendar.timeZone.nextDaylightSavingTimeTransition(after: left),
                      transition > left && transition < day.end && transition <= end {
                    let a = minute(left)
                    let b = minute(transition.addingTimeInterval(-0.001)) + 0.001 / 60
                    if b > a { intervals.append(Span(start: a, end: b, color: color)) }
                    left = transition
                }
                let a = minute(left)
                let b = minute(end)
                if b > a { intervals.append(Span(start: a, end: b, color: color)) }
            }

            let sorted = intervals.sorted { lhs, rhs in
                lhs.start != rhs.start ? lhs.start < rhs.start : lhs.end > rhs.end
            }
            var output: [Block] = []
            var group: [(Span, Int)] = []
            var ends: [Double] = []
            var groupEnd: Double = -1
            func emit() {
                output += group.map { span, lane in
                    Block(start: span.start, end: span.end, color: span.color, lane: lane, lanes: ends.count)
                }
                group.removeAll(keepingCapacity: true)
                ends.removeAll(keepingCapacity: true)
                groupEnd = -1
            }
            for span in sorted {
                // Reserve a few minutes for very short blocks' LCD markers.
                let end = max(span.end, span.start + 26)
                if span.start >= groupEnd { emit() }
                let lane = ends.firstIndex { $0 <= span.start } ?? ends.count
                if lane == ends.count { ends.append(end) } else { ends[lane] = end }
                group.append((span, lane))
                groupEnd = max(groupEnd, end)
            }
            emit()
            return Day(date: day.start, allDay: rows.filter(\.allDay).map(model.color(for:)), timed: output)
        }
        days = Self.intervals(for: range, model: model).map(drawDay)
    }
}
