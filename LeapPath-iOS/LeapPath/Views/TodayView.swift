import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: PlanStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    progressCard
                    habitList
                    heatCard
                }
                .padding()
            }
            .background(AppTheme.ink.ignoresSafeArea())
            .navigationTitle("跃径")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("LEAP PATH")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.jade)
                .tracking(2)
            Text(store.todayLabel)
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppTheme.sand)
            Text("当前：\(store.currentStage.title)")
                .font(.subheadline)
                .foregroundStyle(AppTheme.muted)
            Text(store.currentStage.subtitle)
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
            if store.offerAchieved {
                Text("已达成阶段2目标（拿到相关 offer）")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppTheme.jade)
            }
        }
        .panelStyle()
    }

    private var progressCard: some View {
        let p = store.todayHabitProgress()
        let ratio = p.total == 0 ? 0.0 : Double(p.done) / Double(p.total)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("今日打卡")
                    .font(.headline)
                    .foregroundStyle(AppTheme.sand)
                Spacer()
                Text("\(p.done)/\(p.total)")
                    .foregroundStyle(AppTheme.jade)
                    .font(.title3.weight(.bold))
            }
            ProgressView(value: ratio)
                .tint(AppTheme.jade)
            Text(durationHint)
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
        }
        .panelStyle()
    }

    private var durationHint: String {
        switch store.currentStage {
        case .stage0:
            return "建议时长：主线60–75分 + 说唱10–15分；周末4–6时"
        case .stage1:
            return "建议时长：弹药35–45分 + 短写/开口 + Capstone；合计约75–90分"
        case .stage2:
            return "建议：周投8–12；短写1篇；口述≥2；说唱可减量"
        }
    }

    private var habitList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("习惯清单")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            Text("说唱／短写／AML 链接在「参考」页，点开跳转，看完勾选。")
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
            ForEach(store.habits) { habit in
                HabitRow(habit: habit)
            }
        }
    }

    private var heatCard: some View {
        let heat = store.recentHeat()
        return VStack(alignment: .leading, spacing: 10) {
            Text("近28日热力")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(heat, id: \.0) { item in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(heatColor(item.1))
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityLabel("\(item.0): \(item.1)")
                }
            }
        }
        .panelStyle()
    }

    private func heatColor(_ count: Int) -> Color {
        if count <= 0 { return Color.black.opacity(0.25) }
        let alpha = min(0.25 + Double(count) * 0.15, 0.95)
        return AppTheme.jade.opacity(alpha)
    }
}

private struct HabitRow: View {
    @EnvironmentObject private var store: PlanStore
    let habit: PlanGoal
    @State private var minutesText = ""

    var body: some View {
        let done = store.isHabitDoneToday(habit.id)
        VStack(alignment: .leading, spacing: 8) {
            Button {
                store.toggleHabit(habit.id)
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(done ? AppTheme.jade : AppTheme.muted)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(habit.title)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(AppTheme.sand)
                            .multilineTextAlignment(.leading)
                        if !habit.notes.isEmpty {
                            Text(habit.notes)
                                .font(.caption)
                                .foregroundStyle(AppTheme.muted)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    Spacer()
                }
            }
            .buttonStyle(.plain)

            HStack {
                TextField("分钟", text: $minutesText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 80)
                Button("记录时长") {
                    let mins = Int(minutesText) ?? 0
                    store.setMinutes(habitID: habit.id, minutes: mins)
                    if mins > 0 { minutesText = "\(mins)" }
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.jade)
                Spacer()
            }
        }
        .panelStyle()
        .onAppear {
            if let existing = store.checkIns.first(where: { $0.dateKey == store.todayKey && $0.habitID == habit.id }),
               existing.minutes > 0 {
                minutesText = "\(existing.minutes)"
            }
        }
    }
}
