import Foundation

enum PlanStage: String, Codable, CaseIterable, Identifiable {
    case stage0 = "阶段0"
    case stage1 = "阶段1"
    case stage2 = "阶段2"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .stage0: return "阶段0 · M14"
        case .stage1: return "阶段1 · Capstone + 弹药"
        case .stage2: return "阶段2 · 海投转行"
        }
    }

    var subtitle: String {
        switch self {
        case .stage0: return "现在 → 2026-12-28"
        case .stage1: return "2026-12-29 → 约 2027-06-01"
        case .stage2: return "约 2027-06-02 → 第12周门闸"
        }
    }
}

enum GoalKind: String, Codable, CaseIterable, Identifiable {
    case milestone = "里程碑"
    case task = "小目标"
    case habit = "习惯"

    var id: String { rawValue }
}

enum GoalStatus: String, Codable {
    case active
    case done
    case archived
}

struct PlanGoal: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var notes: String
    var kind: GoalKind
    var status: GoalStatus
    var stage: PlanStage?
    var dueLabel: String
    var sortOrder: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        kind: GoalKind,
        status: GoalStatus = .active,
        stage: PlanStage? = nil,
        dueLabel: String = "",
        sortOrder: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.kind = kind
        self.status = status
        self.stage = stage
        self.dueLabel = dueLabel
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}

struct DailyCheckIn: Identifiable, Codable, Hashable {
    var id: UUID
    var dateKey: String
    var habitID: UUID
    var done: Bool
    var minutes: Int
    var note: String

    init(
        id: UUID = UUID(),
        dateKey: String,
        habitID: UUID,
        done: Bool = true,
        minutes: Int = 0,
        note: String = ""
    ) {
        self.id = id
        self.dateKey = dateKey
        self.habitID = habitID
        self.done = done
        self.minutes = minutes
        self.note = note
    }
}

struct Stage2WeekLog: Identifiable, Codable, Hashable {
    var id: Int { week }
    var week: Int
    var applications: Int
    var interviews: Int
    var casesWritten: Int
    var mockInterviews: Int
    var note: String
    var completed: Bool
}

enum GateType: String, Codable, CaseIterable, Identifiable {
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"
    case none = "未判定"

    var id: String { rawValue }

    var meaning: String {
        switch self {
        case .a: return "执行不足／简历弱 → 改简历，不读硕不报贵证"
        case .b: return "有面、卡经验 → 短AML课 + 继续投"
        case .c: return "面到较深仍挂 → 补英文／降预期／接合约"
        case .d: return "全面打不开 → 短课 + 评估兼读硕，投递不断"
        case .none: return "尚未到第12周门闸"
        }
    }
}

struct GateReview: Codable, Hashable {
    var applications: Int
    var replies: Int
    var interviews: Int
    var finalRounds: Int
    var offers: Int
    var rejectNoExp: Int
    var rejectEnglish: Int
    var rejectFitPay: Int
    var rejectNoReply: Int
    var rejectOther: Int
    var kycShareOK: Bool
    var avoidedTraineeOK: Bool
    var recruiterReviewed: Bool
    var casesReady: Bool
    var starsReady: Bool
    var decidedType: GateType
    var nextAction: String
    var reviewedAt: Date?

    static var empty: GateReview {
        GateReview(
            applications: 0,
            replies: 0,
            interviews: 0,
            finalRounds: 0,
            offers: 0,
            rejectNoExp: 0,
            rejectEnglish: 0,
            rejectFitPay: 0,
            rejectNoReply: 0,
            rejectOther: 0,
            kycShareOK: false,
            avoidedTraineeOK: false,
            recruiterReviewed: false,
            casesReady: false,
            starsReady: false,
            decidedType: .none,
            nextAction: "",
            reviewedAt: nil
        )
    }

    mutating func suggestType() {
        if offers > 0 {
            decidedType = .none
            nextAction = "已有相关 offer，阶段2目标达成，可结束本计划主线。"
            return
        }
        if applications < 60 || (!recruiterReviewed && interviews == 0) {
            decidedType = .a
        } else if interviews >= 3 && rejectNoExp >= max(1, interviews / 2) {
            decidedType = .b
        } else if finalRounds >= 1 {
            decidedType = .c
        } else if applications >= 80 && interviews <= 1 {
            decidedType = .d
        } else if interviews >= 3 {
            decidedType = .b
        } else {
            decidedType = .a
        }
        nextAction = decidedType.meaning
    }
}
