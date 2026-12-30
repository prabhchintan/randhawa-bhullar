// The turn of the year, checked against the real TimeScale.swift: the seconds
// either side of midnight on 31 December, then the finished year stepped back
// to from January. Nothing here ships. From the repo root:
//
//   swiftc -O -parse-as-library Bhullar/Shared/TimeScale.swift \
//     scripts/yearturn.swift -o /tmp/yearturn && /tmp/yearturn
//
// Prints one line per kind of failure and exits 1 on any,
// or when nothing was checked.
import Foundation

@main
struct YearTurn {
    static let everyZone = ["America/New_York", "America/Los_Angeles", "Europe/London", "Asia/Kolkata",
                            "Pacific/Auckland", "Pacific/Kiritimati", "UTC"]
    static var checks = 0
    static var failures: [String: (count: Int, first: String)] = [:]

    static func expect(_ ok: Bool, _ what: String, _ detail: @autoclosure () -> String) {
        checks += 1
        guard !ok else { return }
        failures[what] = (failures[what, default: (0, detail())].count + 1, failures[what]?.first ?? detail())
    }

    /// ContentView.referenceDate, one year back. Keep the two the same.
    static func lastYear(from date: Date, _ calendar: Calendar) -> Date {
        let shifted = calendar.date(byAdding: .year, value: -1, to: date)!
        #if BEFORE
        return shifted
        #else
        return calendar.dateInterval(of: .year, for: shifted)!.end.addingTimeInterval(-1)
        #endif
    }

    static func main() {
        // Zones by name to run a part of the check, or none for all of it.
        var zones = Array(CommandLine.arguments.dropFirst())
        if zones.isEmpty { zones = everyZone }
        // First weekday and the days a first week needs: US, ISO, Monday, Saturday.
        let weeks = [(1, 1), (2, 4), (2, 1), (7, 1)]
        for zone in zones {
            for (firstWeekday, minimumDays) in weeks {
                var calendar = Calendar(identifier: .gregorian)
                calendar.timeZone = TimeZone(identifier: zone)!
                calendar.firstWeekday = firstWeekday
                calendar.minimumDaysInFirstWeek = minimumDays
                for year in 2024...2032 { turn(into: year, calendar, "\(zone) \(firstWeekday)/\(minimumDays) \(year)") }
            }
        }
        for (what, failure) in failures.sorted(by: { $0.key < $1.key }) {
            print("FAILED \(what): \(failure.count) times, first at \(failure.first)")
        }
        print("\(checks) checks, \(failures.values.reduce(0) { $0 + $1.count }) failed")
        // A run that checked nothing is not a pass: swiftc -O once dropped the
        // default zones and this printed "0 checks, 0 failed" and exited 0.
        exit(failures.isEmpty && checks > 0 ? 0 : 1)
    }

    static func turn(into year: Int, _ calendar: Calendar, _ name: String) {
        let midnight = calendar.date(from: DateComponents(year: year, month: 1, day: 1))!
        let before = midnight.addingTimeInterval(-1)
        let length = calendar.dateComponents([.day], from: calendar.date(byAdding: .year, value: -1, to: midnight)!, to: midnight).day!

        // 23:59:59 fills the old year; the next second starts the new one.
        for scale in [TimeScale.months, .weeks, .days] {
            let old = scale.position(date: before, calendar: calendar)
            let new = scale.position(date: midnight, calendar: calendar)
            expect(old.percent == 100 && old.remaining == 0, "\(scale) full at 23:59:59", "\(name): \(old)")
            expect(new.index == 1, "\(scale) at one at midnight", "\(name): \(new)")
        }
        expect(TimeScale.days.position(date: before, calendar: calendar).total == length, "days in the year", name)

        // Stepping back from each of the first ten days, morning and night.
        // Each distinct reference has its dots walked once.
        var walked: Set<Date> = []
        for hours in stride(from: 0, to: 240, by: 12) {
            let now = midnight.addingTimeInterval(Double(hours) * 3600 + 1)
            let reference = lastYear(from: now, calendar)
            expect(calendar.component(.year, from: reference) == year - 1, "one year back", "\(name)")
            guard walked.insert(reference).inserted else { continue }
            for scale in [TimeScale.months, .weeks, .days] {
                let position = scale.position(date: reference, calendar: calendar)
                expect(position.percent == 100, "last year's \(scale) whole", "\(name): \(position)")
                var end: Date?
                for unit in 1...position.total {
                    guard let interval = scale.interval(ofUnit: unit, containing: reference, calendar: calendar) else {
                        expect(false, "\(scale) dot has a span", "\(name) \(unit)"); continue
                    }
                    // OpenedDot.isFuture: "Not yet. This one has not happened."
                    expect(unit <= position.index, "last year's \(scale) dot opens", "\(name) dot \(unit)")
                    expect(end == nil || end == interval.start, "\(scale) dots meet", "\(name) dot \(unit)")
                    end = interval.end
                    // A moment inside the dot's span and year lights that dot.
                    let middle = interval.start.addingTimeInterval(interval.duration / 2)
                    if calendar.isDate(middle, equalTo: reference, toGranularity: .year) {
                        expect(scale.position(date: middle, calendar: calendar).index == unit,
                               "\(scale) dot holds its own days", "\(name) dot \(unit)")
                    }
                }
                expect(end.map { $0 >= midnight } ?? false, "\(scale) reach the year's end", name)
            }
        }
    }
}
