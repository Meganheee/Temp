import SwiftUI

struct ReferenceView: View {
    @EnvironmentObject private var store: PlanStore
    @State private var filter: ResourceCategory? = nil

    private var resources: [LearningResource] {
        let all = SeedResources.all
        guard let filter else { return all }
        return all.filter { $0.category == filter }
    }

    private var progress: (done: Int, total: Int) {
        let total = SeedResources.all.count
        let done = SeedResources.all.filter { store.isResourceDone($0.id) }.count
        return (done, total)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    filterBar
                    ForEach(ResourceCategory.allCases) { category in
                        let items = resources.filter { $0.category == category }
                        if !items.isEmpty {
                            section(category, items: items)
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.ink.ignoresSafeArea())
            .navigationTitle("参考资料")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("点链接跳转学习，看完勾选")
                .font(.headline)
                .foregroundStyle(AppTheme.sand)
            Text("已完成 \(progress.done)/\(progress.total)。说唱／短写可反复练；勾选表示「本轮已过一遍」。")
                .font(.caption)
                .foregroundStyle(AppTheme.muted)
            ProgressView(value: Double(progress.done), total: Double(max(progress.total, 1)))
                .tint(AppTheme.jade)
        }
        .panelStyle()
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "全部", selected: filter == nil) { filter = nil }
                ForEach(ResourceCategory.allCases) { cat in
                    filterChip(title: cat.rawValue, selected: filter == cat) {
                        filter = cat
                    }
                }
            }
        }
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(selected ? AppTheme.jade.opacity(0.25) : AppTheme.panel)
                .foregroundStyle(selected ? AppTheme.jade : AppTheme.muted)
                .overlay(
                    Capsule().stroke(AppTheme.line, lineWidth: 1)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func section(_ category: ResourceCategory, items: [LearningResource]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(category.rawValue, systemImage: category.icon)
                .font(.headline)
                .foregroundStyle(AppTheme.jade)
            ForEach(items) { item in
                ResourceRow(resource: item)
            }
        }
    }
}

private struct ResourceRow: View {
    @EnvironmentObject private var store: PlanStore
    let resource: LearningResource

    private var done: Bool {
        store.isResourceDone(resource.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Button {
                    store.toggleResource(resource.id)
                } label: {
                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(done ? AppTheme.jade : AppTheme.muted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(done ? "取消完成" : "标记完成")

                VStack(alignment: .leading, spacing: 4) {
                    Text(resource.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(done ? AppTheme.muted : AppTheme.sand)
                        .strikethrough(done)
                    Text(resource.detail)
                        .font(.caption)
                        .foregroundStyle(AppTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(resource.minutesHint)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AppTheme.warn)
                }
                Spacer(minLength: 0)
            }

            if let url = resource.url {
                Link(destination: url) {
                    HStack {
                        Image(systemName: "arrow.up.right.square")
                        Text("打开链接学习")
                        Spacer()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.jade)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(AppTheme.jade.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            } else {
                Text("无外链 · 按说明在本地完成即可勾选")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.muted)
            }
        }
        .panelStyle()
    }
}
