import SwiftUI

/// Main shell: four tabs from the pre-build blueprint.
struct RootTabView: View {
    @EnvironmentObject private var session: AppSessionCoordinator

    var body: some View {
        TabView(selection: $session.selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppSessionCoordinator.Tab.home)

            TasksView()
                .tabItem { Label("Tasks", systemImage: "checklist") }
                .tag(AppSessionCoordinator.Tab.tasks)

            BlocksView()
                .tabItem { Label("Blocks", systemImage: "hand.raised.fill") }
                .tag(AppSessionCoordinator.Tab.blocks)

            ProgressDashboardView()
                .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(AppSessionCoordinator.Tab.progress)
        }
        .tint(DesignTokens.resolvedAccent)
    }
}

#Preview {
    RootTabView()
        .environmentObject(AppSessionCoordinator())
}
