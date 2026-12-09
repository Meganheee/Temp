import SwiftUI

struct GoalsView: View {
    @EnvironmentObject private var store: PlanStore
    @State private var title = ""
    @State private var notes = ""
    @State private var kind: GoalKind = .task
    @State private var stage: PlanStage? = .stage1
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    addForm
                    customGoals
                    dangerZone
                }
                .padding()
            }
            .background(AppTheme.ink.ignoresSafeArea())
            .navigationTitle("小目标")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .confirmationDialog("重置为种子计划？本地打卡会清空。", isPresented: $showResetConfirm) {
                Button("重置", role: .destructive) { store.resetToSeed() }
                Button("取消", role: .cancel) {}
            }
        }
    }

    private var addForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("添加小目标（可无限拆）")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            TextField("标题", text: $title)
                .textFieldStyle(.roundedBorder)
            TextField("备注", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)
            Picker("类型", selection: $kind) {
                ForEach(GoalKind.allCases) { k in
                    Text(k.rawValue).tag(k)
                }
            }
            .pickerStyle(.segmented)
            Picker("归属阶段", selection: $stage) {
                ForEach(PlanStage.allCases) { s in
                    Text(s.rawValue).tag(Optional(s))
                }
            }
            Button("加入") {
                store.addGoal(title: title, kind: kind, notes: notes, stage: stage)
                title = ""
                notes = ""
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.jade)
            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .panelStyle()
    }

    private var customGoals: some View {
        let extras = store.goals.filter { goal in
            // show user-added-looking active tasks: all non-archived, newest first among tasks/habits user might add
            true
        }
        .sorted { $0.createdAt > $1.createdAt }

        return VStack(alignment: .leading, spacing: 10) {
            Text("全部目标（点选完成）")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            ForEach(extras.filter { $0.status != .archived }) { goal in
                Button {
                    store.toggleMilestone(goal.id)
                } label: {
                    HStack(alignment: .top) {
                        Image(systemName: goal.status == .done ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(goal.status == .done ? AppTheme.jade : AppTheme.muted)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(goal.title)
                                .foregroundStyle(AppTheme.sand)
                                .strikethrough(goal.status == .done)
                            HStack(spacing: 8) {
                                Text(goal.kind.rawValue)
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.jade)
                                if let s = goal.stage {
                                    Text(s.rawValue)
                                        .font(.caption2)
                                        .foregroundStyle(AppTheme.muted)
                                }
                            }
                            if !goal.notes.isEmpty {
                                Text(goal.notes)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.muted)
                            }
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
                .panelStyle()
            }
        }
    }

    private var dangerZone: some View {
        Button("重置为初始计划种子") {
            showResetConfirm = true
        }
        .foregroundStyle(.red.opacity(0.85))
        .frame(maxWidth: .infinity)
        .panelStyle()
    }
}
