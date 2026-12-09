import Foundation

enum HKDate {
    static let timeZone = TimeZone(identifier: "Asia/Hong_Kong") ?? .current

    private static let keyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = timeZone
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static let displayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "zh_HK")
        f.timeZone = timeZone
        f.dateFormat = "yyyy年M月d日 EEEE"
        return f
    }()

    static func dateKey(_ date: Date = Date()) -> String {
        keyFormatter.string(from: date)
    }

    static func display(_ date: Date = Date()) -> String {
        displayFormatter.string(from: date)
    }

    static func parseKey(_ key: String) -> Date? {
        keyFormatter.date(from: key)
    }

    /// Capstone Final = 2027-06-01 → Stage2 start 2027-06-02; gate ≈ +12 weeks
    static let m14ExamKey = "2026-12-28"
    static let stage1StartKey = "2026-12-29"
    static let capstoneFinalKey = "2027-06-01"
    static let stage2StartKey = "2027-06-02"
    static let workshop1 = "2027-04-04"
    static let workshop2 = "2027-04-25"
    static let workshop3 = "2027-05-16"
    static let enrollDeadline = "2027-03-08"

    static func currentStage(on date: Date = Date()) -> PlanStage {
        let key = dateKey(date)
        if key <= m14ExamKey { return .stage0 }
        if key <= capstoneFinalKey { return .stage1 }
        return .stage2
    }

    static func stage2WeekNumber(on date: Date = Date()) -> Int? {
        guard let start = parseKey(stage2StartKey) else { return nil }
        let cal = Calendar(identifier: .gregorian)
        var hkCal = cal
        hkCal.timeZone = timeZone
        let startDay = hkCal.startOfDay(for: start)
        let today = hkCal.startOfDay(for: date)
        guard today >= startDay else { return nil }
        let days = hkCal.dateComponents([.day], from: startDay, to: today).day ?? 0
        let week = days / 7 + 1
        return min(max(week, 1), 12)
    }

    static func stage2GateDateKey() -> String {
        guard let start = parseKey(stage2StartKey) else { return "2027-08-25" }
        let end = Calendar(identifier: .gregorian).date(byAdding: .day, value: 83, to: start) ?? start
        return dateKey(end)
    }
}
