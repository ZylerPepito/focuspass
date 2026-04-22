import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var session: AppSessionCoordinator
    @State private var showTaskSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                    titleRow
                    subtitle
                    startButton
                    activeTaskHint
                    avoidingCard
                }
                .padding(DesignTokens.Spacing.md)
            }
            .background(DesignTokens.screenBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
            .sheet(isPresented: $showTaskSheet) {
                TaskSessionView()
                    .environmentObject(session)
            }
        }
    }

    private var titleRow: some View {
        HStack {
            Text("FocusPass")
                .font(.system(size: 38, weight: .heavy))
            Spacer()
            NavigationLink {
                SettingsView()
            } label: {
                Image(systemName: "gearshape")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(DesignTokens.resolvedAccent)
            }
        }
    }

    private var subtitle: some View {
        Text("Pick a task in the Tasks tab, start your focus session here, and manage avoided apps in the Blocks tab.")
            .font(DesignTokens.Typography.body)
            .foregroundStyle(.secondary)
            .lineSpacing(3)
    }

    private var startButton: some View {
        Button {
            showTaskSheet = true
        } label: {
            HStack {
                Text("Start focus session")
                    .font(DesignTokens.Typography.headline)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .padding(.vertical, 18)
            .padding(.horizontal, 22)
        }
        .buttonStyle(.plain)
        .background(DesignTokens.resolvedAccent)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: DesignTokens.resolvedAccent.opacity(0.28), radius: 10, x: 0, y: 6)
    }

    private var activeTaskHint: some View {
        Text(session.activeTask.map { "Active task: \($0.title)" } ?? "No task selected - choose one in Tasks.")
            .font(DesignTokens.Typography.body.weight(.semibold))
            .frame(maxWidth: .infinity)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
    }

    private var avoidingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Apps I'm avoiding")
                .font(DesignTokens.Typography.headline)
            Text(session.blockedAppSummary())
                .font(DesignTokens.Typography.body)
                .foregroundStyle(.secondary)
            Button("Edit in Blocks") {
                session.selectedTab = .blocks
            }
            .buttonStyle(.plain)
            .font(DesignTokens.Typography.headline)
            .foregroundStyle(DesignTokens.resolvedAccent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

}

private struct SettingsView: View {
    @AppStorage("focuspass.appearance") private var appearance: String = "system"
    @AppStorage("focuspass.haptics") private var hapticsEnabled: Bool = true

    var body: some View {
        List {
            Section("Appearance") {
                Picker("Mode", selection: $appearance) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
                .pickerStyle(.segmented)
            }
            Section("Feedback") {
                Toggle("Haptics", isOn: $hapticsEnabled)
            }
            Section("About") {
                Text("FocusPass - local first focus tasks.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    HomeView()
        .environmentObject(AppSessionCoordinator())
}
