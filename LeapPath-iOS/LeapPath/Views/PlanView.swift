import SwiftUI

struct PlanView: View {
    @EnvironmentObject private var store: PlanStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    stageBanner
                    keyDates
                    ForEach(PlanStage.allCases) { stage in
                        stageSection(stage)
                    }
                }
                .padding()
            }
            .background(AppTheme.ink.ignoresSafeArea())
            .navigationTitle("计划 0–2")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var stageBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("成功定义")
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
            Text("拿到 KYC／CDD／EDD／AML 相关岗（含合约）即达标。计划做到阶段2为止。")
                .foregroundStyle(AppTheme.sand)
            Text("不做主线：CAMS/CFE、全日制专修硕、HKICPA入会、阶段3爬坡")
                .font(.caption)
                .foregroundStyle(AppTheme.warn)
        }
        .panelStyle()
    }

    private var keyDates: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("关键日期（香港）")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            dateRow("M14", HKDate.m14ExamKey)
            dateRow("Capstone 报名截止", HKDate.enrollDeadline)
            dateRow("Workshop D组", "\(HKDate.workshop1) / \(HKDate.workshop2) / \(HKDate.workshop3)")
            dateRow("Capstone Final", HKDate.capstoneFinalKey)
            dateRow("阶段2开战", HKDate.stage2StartKey)
            dateRow("阶段2门闸≈", store.gateDateLabel)
        }
        .panelStyle()
    }

    private func dateRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(AppTheme.muted)
            Spacer()
            Text(value).foregroundStyle(AppTheme.jade).font(.subheadline.weight(.semibold))
        }
    }

    private func stageSection(_ stage: PlanStage) -> some View {
        let items = store.milestones.filter { $0.stage == stage }
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(stage.title)
                    .font(.headline)
                    .foregroundStyle(stage == store.currentStage ? AppTheme.jade : AppTheme.sand)
                if stage == store.currentStage {
                    Text("进行中")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.jade.opacity(0.2))
                        .foregroundStyle(AppTheme.jade)
                        .clipShape(Capsule())
                }
            }
            Text(stage.subtitle)
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
            ForEach(items) { item in
                Button {
                    store.toggleMilestone(item.id)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: item.status == .done ? "checkmark.square.fill" : "square")
                            .foregroundStyle(item.status == .done ? AppTheme.jade : AppTheme.muted)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(item.status == .done ? AppTheme.muted : AppTheme.sand)
                                .strikethrough(item.status == .done)
                            if !item.dueLabel.isEmpty {
                                Text(item.dueLabel)
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.jade)
                            }
                            if !item.notes.isEmpty {
                                Text(item.notes)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.muted)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .panelStyle()
    }
}
