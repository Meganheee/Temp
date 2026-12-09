import Foundation

enum SeedData {
    static func defaultHabits() -> [PlanGoal] {
        [
            PlanGoal(
                title: "主线学习（M14／Capstone／弹药）",
                notes: "阶段0偏M14；阶段1平日35–45分给转行弹药；阶段2含投递",
                kind: .habit,
                dueLabel: "每日",
                sortOrder: 0
            ),
            PlanGoal(
                title: "英文正式短写 25–30 分",
                notes: "Fact → Analysis → Next；KYC/AML 场景优先",
                kind: .habit,
                dueLabel: "每日",
                sortOrder: 1
            ),
            PlanGoal(
                title: "英文说唱／开口 10–20 分",
                notes: "保开口；阶段0可压到10–15分",
                kind: .habit,
                dueLabel: "每日",
                sortOrder: 2
            ),
            PlanGoal(
                title: "周末大块学习",
                notes: "阶段0: 4–6时；阶段1按Capstone；阶段2含投递复盘",
                kind: .habit,
                dueLabel: "周末",
                sortOrder: 3
            ),
        ]
    }

    static func defaultMilestones() -> [PlanGoal] {
        [
            PlanGoal(title: "完成 M14 考试", notes: "2026-12-28 14:30–17:30", kind: .milestone, stage: .stage0, dueLabel: "2026-12-28", sortOrder: 0),
            PlanGoal(title: "查 M14 成绩并截图", notes: "约 2027-02-25", kind: .task, stage: .stage1, dueLabel: "≈2027-02-25", sortOrder: 1),
            PlanGoal(title: "报名 Capstone 香港 D 组并缴费", notes: "截止约 2027-03-08 14:00；志愿 D，备选 B", kind: .milestone, stage: .stage1, dueLabel: "≤2027-03-08", sortOrder: 2),
            PlanGoal(title: "Workshop #1 全勤", notes: "2027-04-04（日）", kind: .milestone, stage: .stage1, dueLabel: "2027-04-04", sortOrder: 3),
            PlanGoal(title: "Workshop #2 全勤", notes: "2027-04-25（日）", kind: .milestone, stage: .stage1, dueLabel: "2027-04-25", sortOrder: 4),
            PlanGoal(title: "Workshop #3 全勤", notes: "2027-05-16（六）", kind: .milestone, stage: .stage1, dueLabel: "2027-05-16", sortOrder: 5),
            PlanGoal(title: "Capstone Final", notes: "2027-06-01 09:30–13:30 BYOD", kind: .milestone, stage: .stage1, dueLabel: "2027-06-01", sortOrder: 6),
            PlanGoal(title: "中英简历终稿（KYC/AML向）", notes: "阶段2弹药 A", kind: .milestone, stage: .stage1, dueLabel: "≤2027-05", sortOrder: 7),
            PlanGoal(title: "STAR 故事卡 ×5", notes: "阶段2弹药 B", kind: .milestone, stage: .stage1, dueLabel: "≤2027-05", sortOrder: 8),
            PlanGoal(title: "英文 case 样稿 ×5", notes: "阶段2弹药 C", kind: .milestone, stage: .stage1, dueLabel: "≤2027-05", sortOrder: 9),
            PlanGoal(title: "AML/KYC 术语一页纸", notes: "阶段2弹药 D", kind: .task, stage: .stage1, dueLabel: "≤2027-05", sortOrder: 10),
            PlanGoal(title: "目标岗位名单 ≥40 + 追踪表", notes: "阶段2弹药 E", kind: .task, stage: .stage1, dueLabel: "≤2027-05", sortOrder: 11),
            PlanGoal(title: "模拟面试 ≥2 次", notes: "开战前", kind: .task, stage: .stage1, dueLabel: "≤2027-05", sortOrder: 12),
            PlanGoal(title: "阶段2开战：周投 8–12", notes: "约 2027-06-02 起", kind: .milestone, stage: .stage2, dueLabel: "W1", sortOrder: 13),
            PlanGoal(title: "第12周门闸复盘 A/B/C/D", notes: "截止约 2027-08-24/25", kind: .milestone, stage: .stage2, dueLabel: "W12", sortOrder: 14),
            PlanGoal(title: "拿到 KYC/CDD/AML 相关 offer", notes: "阶段2成功定义；达成即可结束主计划", kind: .milestone, stage: .stage2, dueLabel: "目标", sortOrder: 15),
        ]
    }

    static func defaultStage2Weeks() -> [Stage2WeekLog] {
        (1...12).map { week in
            var note = ""
            switch week {
            case 1: note = "开火：投10–12；顾问投递；自我介绍定稿"
            case 2: note = "改简历头条5条"
            case 3: note = "模面2次：无经验怎么答"
            case 4: note = "月末小复盘：面试数／哪类岗有回音"
            case 5: note = "KYC/CDD/EDD/合约占比≥70%"
            case 6: note = "少投应届管培；多投 training provided"
            case 7: note = "有面试则全力准备"
            case 8: note = "中期信号：面试≥3 / 投≥60仍无面 / 卡经验"
            case 9: note = "针对高频拒因专项练"
            case 10: note = "扩大支付／券商／尽调外包"
            case 11: note = "模面2次；差点拿下的复盘"
            case 12: note = "停一天海投，做 A/B/C/D 门闸"
            default: break
            }
            return Stage2WeekLog(
                week: week,
                applications: 0,
                interviews: 0,
                casesWritten: 0,
                mockInterviews: 0,
                note: note,
                completed: false
            )
        }
    }
}
