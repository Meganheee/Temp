import Foundation
import Combine

@MainActor
final class PlanStore: ObservableObject {
    @Published var goals: [PlanGoal] = []
    @Published var checkIns: [DailyCheckIn] = []
    @Published var stage2Weeks: [Stage2WeekLog] = []
    @Published var gate: GateReview = .empty
    @Published var offerAchieved: Bool = false
    @Published var completedResourceIDs: Set<String> = []

    private let fileName = "leap_path_store.json"

    private struct Snapshot: Codable {
        var goals: [PlanGoal]
        var checkIns: [DailyCheckIn]
        var stage2Weeks: [Stage2WeekLog]
        var gate: GateReview
        var offerAchieved: Bool
        var completedResourceIDs: [String]?
    }

    init() {
        load()
        if goals.isEmpty {
            goals = SeedData.defaultHabits() + SeedData.defaultMilestones()
            stage2Weeks = SeedData.defaultStage2Weeks()
            save()
        }
    }

    var todayKey: String { HKDate.dateKey() }
    var todayLabel: String { HKDate.display() }
    var currentStage: PlanStage { HKDate.currentStage() }
    var stage2Week: Int? { HKDate.stage2WeekNumber() }
    var gateDateLabel: String { HKDate.stage2GateDateKey() }

    var habits: [PlanGoal] {
        goals.filter { $0.kind == .habit && $0.status == .active }
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    var milestones: [PlanGoal] {
        goals.filter { $0.kind != .habit && $0.status != .archived }
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    func isHabitDoneToday(_ habitID: UUID) -> Bool {
        checkIns.contains { $0.dateKey == todayKey && $0.habitID == habitID && $0.done }
    }

    func todayHabitProgress() -> (done: Int, total: Int) {
        let total = habits.count
        let done = habits.filter { isHabitDoneToday($0.id) }.count
        return (done, total)
    }

    func toggleHabit(_ habitID: UUID) {
        if let idx = checkIns.firstIndex(where: { $0.dateKey == todayKey && $0.habitID == habitID }) {
            checkIns[idx].done.toggle()
            if !checkIns[idx].done {
                checkIns[idx].minutes = 0
            }
        } else {
            checkIns.append(DailyCheckIn(dateKey: todayKey, habitID: habitID, done: true))
        }
        save()
    }

    func setMinutes(habitID: UUID, minutes: Int) {
        if let idx = checkIns.firstIndex(where: { $0.dateKey == todayKey && $0.habitID == habitID }) {
            checkIns[idx].minutes = minutes
            checkIns[idx].done = minutes > 0 || checkIns[idx].done
        } else {
            checkIns.append(DailyCheckIn(dateKey: todayKey, habitID: habitID, done: minutes > 0, minutes: minutes))
        }
        save()
    }

    func toggleMilestone(_ id: UUID) {
        guard let idx = goals.firstIndex(where: { $0.id == id }) else { return }
        goals[idx].status = goals[idx].status == .done ? .active : .done
        if goals[idx].title.contains("拿到 KYC") && goals[idx].status == .done {
            offerAchieved = true
        }
        save()
    }

    func addGoal(title: String, kind: GoalKind, notes: String, stage: PlanStage?) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let order = (goals.map(\.sortOrder).max() ?? 0) + 1
        goals.append(
            PlanGoal(
                title: trimmed,
                notes: notes,
                kind: kind,
                stage: stage,
                sortOrder: order
            )
        )
        save()
    }

    func updateStage2Week(_ week: Stage2WeekLog) {
        guard let idx = stage2Weeks.firstIndex(where: { $0.week == week.week }) else { return }
        stage2Weeks[idx] = week
        save()
    }

    func saveGate() {
        gate.reviewedAt = Date()
        save()
    }

    func autoSuggestGate() {
        gate.suggestType()
        saveGate()
    }

    func recentHeat(days: Int = 28) -> [(String, Int)] {
        guard let today = HKDate.parseKey(todayKey) else { return [] }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = HKDate.timeZone
        return (0..<days).reversed().compactMap { offset -> (String, Int)? in
            guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = HKDate.dateKey(d)
            let count = checkIns.filter { $0.dateKey == key && $0.done }.count
            return (key, count)
        }
    }

    func isResourceDone(_ id: String) -> Bool {
        completedResourceIDs.contains(id)
    }

    func toggleResource(_ id: String) {
        if completedResourceIDs.contains(id) {
            completedResourceIDs.remove(id)
        } else {
            completedResourceIDs.insert(id)
        }
        save()
    }

    // MARK: - Persistence

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent(fileName)
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let snap = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return }
        goals = snap.goals
        checkIns = snap.checkIns
        stage2Weeks = snap.stage2Weeks
        gate = snap.gate
        offerAchieved = snap.offerAchieved
        completedResourceIDs = Set(snap.completedResourceIDs ?? [])
    }

    func save() {
        let snap = Snapshot(
            goals: goals,
            checkIns: checkIns,
            stage2Weeks: stage2Weeks,
            gate: gate,
            offerAchieved: offerAchieved,
            completedResourceIDs: Array(completedResourceIDs).sorted()
        )
        if let data = try? JSONEncoder().encode(snap) {
            try? data.write(to: fileURL, options: [.atomic])
        }
    }

    func resetToSeed() {
        goals = SeedData.defaultHabits() + SeedData.defaultMilestones()
        checkIns = []
        stage2Weeks = SeedData.defaultStage2Weeks()
        gate = .empty
        offerAchieved = false
        completedResourceIDs = []
        save()
    }
}
