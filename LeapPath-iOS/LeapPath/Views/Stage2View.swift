import SwiftUI

struct Stage2View: View {
    @EnvironmentObject private var store: PlanStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    overview
                    ForEach(store.stage2Weeks) { week in
                        WeekCard(week: week)
                    }
                    GateReviewCard()
                }
                .padding()
            }
            .background(AppTheme.ink.ignoresSafeArea())
            .navigationTitle("阶段2作战")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("12周海投 + 第12周门闸")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            if let w = store.stage2Week {
                Text("当前约为第 \(w) 周（按 \(HKDate.stage2StartKey) 开战估算）")
                    .foregroundStyle(AppTheme.jade)
            } else {
                Text("尚未到开战日 \(HKDate.stage2StartKey)。现在先攒弹药。")
                    .foregroundStyle(AppTheme.muted)
            }
            Text("门闸日约 \(store.gateDateLabel)。有相关 offer 可提前结束。")
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
            Toggle("已拿到相关 offer（阶段2达标）", isOn: Binding(
                get: { store.offerAchieved },
                set: {
                    store.offerAchieved = $0
                    store.save()
                }
            ))
            .tint(AppTheme.jade)
            .foregroundStyle(AppTheme.sand)
        }
        .panelStyle()
    }
}

private struct WeekCard: View {
    @EnvironmentObject private var store: PlanStore
    @State var week: Stage2WeekLog

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("第 \(week.week) 周")
                    .font(.headline)
                    .foregroundStyle(AppTheme.sand)
                Spacer()
                Toggle("完成", isOn: Binding(
                    get: { week.completed },
                    set: {
                        week.completed = $0
                        store.updateStage2Week(week)
                    }
                ))
                .labelsHidden()
                .tint(AppTheme.jade)
            }
            Text(week.note)
                .font(.caption)
                .foregroundStyle(AppTheme.muted)

            stepper("投递", value: $week.applications)
            stepper("面试", value: $week.interviews)
            stepper("Case篇数", value: $week.casesWritten)
            stepper("模面", value: $week.mockInterviews)

            TextField("备注", text: $week.note, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)

            Button("保存本周") {
                store.updateStage2Week(week)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppTheme.jade)
        }
        .panelStyle()
        .onAppear {
            if let latest = store.stage2Weeks.first(where: { $0.week == week.week }) {
                week = latest
            }
        }
    }

    private func stepper(_ title: String, value: Binding<Int>) -> some View {
        Stepper(value: Binding(
            get: { value.wrappedValue },
            set: {
                value.wrappedValue = $0
                store.updateStage2Week(week)
            }
        ), in: 0...99) {
            Text("\(title)：\(value.wrappedValue)")
                .foregroundStyle(AppTheme.sand)
        }
    }
}

private struct GateReviewCard: View {
    @EnvironmentObject private var store: PlanStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("第12周门闸复盘")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            Text("用数据判定 A/B/C/D，再决定短课／证书／兼读硕。")
                .font(.caption)
                .foregroundStyle(AppTheme.muted)

            groupTitle("数量")
            intField("净投递", value: $store.gate.applications)
            intField("有回复", value: $store.gate.replies)
            intField("面试", value: $store.gate.interviews)
            intField("终轮", value: $store.gate.finalRounds)
            intField("Offer", value: $store.gate.offers)

            groupTitle("拒因次数")
            intField("无相关经验", value: $store.gate.rejectNoExp)
            intField("英文", value: $store.gate.rejectEnglish)
            intField("人岗/薪资", value: $store.gate.rejectFitPay)
            intField("无反馈", value: $store.gate.rejectNoReply)
            intField("其他", value: $store.gate.rejectOther)

            groupTitle("质量勾选")
            toggleRow("KYC类岗位占比≥60%", $store.gate.kycShareOK)
            toggleRow("基本避开仅限应届管培", $store.gate.avoidedTraineeOK)
            toggleRow("顾问看过简历", $store.gate.recruiterReviewed)
            toggleRow("Case样稿≥3可展示", $store.gate.casesReady)
            toggleRow("STAR五卡能英文讲", $store.gate.starsReady)

            Picker("判定类型", selection: $store.gate.decidedType) {
                ForEach(GateType.allCases) { t in
                    Text(t.rawValue).tag(t)
                }
            }
            .pickerStyle(.segmented)

            Text(store.gate.decidedType.meaning)
                .font(.caption)
                .foregroundStyle(AppTheme.warn)

            TextField("下一步行动", text: $store.gate.nextAction, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...5)

            HStack {
                Button("按规则自动建议") {
                    store.autoSuggestGate()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.jade)

                Button("保存复盘") {
                    store.saveGate()
                }
                .foregroundStyle(AppTheme.jade)
            }

            if let at = store.gate.reviewedAt {
                Text("上次保存：\(at.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.muted)
            }
        }
        .panelStyle()
    }

    private func groupTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppTheme.jade)
            .padding(.top, 4)
    }

    private func intField(_ title: String, value: Binding<Int>) -> some View {
        HStack {
            Text(title).foregroundStyle(AppTheme.sand)
            Spacer()
            TextField("0", value: value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 64)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func toggleRow(_ title: String, _ value: Binding<Bool>) -> some View {
        Toggle(title, isOn: value)
            .tint(AppTheme.jade)
            .foregroundStyle(AppTheme.sand)
    }
}
