import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("今日", systemImage: "checkmark.circle") }
            PlanView()
                .tabItem { Label("计划", systemImage: "flag") }
            ReferenceView()
                .tabItem { Label("参考", systemImage: "book") }
            Stage2View()
                .tabItem { Label("阶段2", systemImage: "briefcase") }
            GoalsView()
                .tabItem { Label("目标", systemImage: "list.bullet.rectangle") }
        }
        .tint(AppTheme.jade)
        .background(AppTheme.ink.ignoresSafeArea())
    }
}
