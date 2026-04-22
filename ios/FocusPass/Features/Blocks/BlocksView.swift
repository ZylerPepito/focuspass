import SwiftUI

struct BlocksView: View {
    @EnvironmentObject private var session: AppSessionCoordinator
    @State private var customLabel = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Distractions")
                        .font(.system(size: 32, weight: .heavy))
                    Text("Toggle apps you want to stay off while focusing. Add your own labels for anything not in the list.")
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Add your own")
                            .font(DesignTokens.Typography.headline)
                        HStack(spacing: 10) {
                            TextField("e.g. News app, mobile game", text: $customLabel)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 12)
                                .background(DesignTokens.inputBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            Button("Add") {
                                session.addCustomBlockedApp(label: customLabel)
                                customLabel = ""
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(DesignTokens.resolvedAccent)
                        }
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                    .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)

                    VStack(spacing: 0) {
                        ForEach(AppSessionCoordinator.presetApps) { app in
                            blockRow(
                                title: app.label,
                                subtitle: app.hint,
                                isOn: Binding(
                                    get: { session.blockedPresetIds.contains(app.id) },
                                    set: { _ in session.togglePresetBlockedApp(id: app.id) }
                                )
                            )
                            Divider().padding(.leading, DesignTokens.Spacing.md)
                        }

                        ForEach(session.customBlockedApps) { app in
                            blockRow(
                                title: app.label,
                                subtitle: "Custom",
                                isOn: Binding(
                                    get: { session.blockedCustomIds.contains(app.id) },
                                    set: { _ in session.toggleCustomBlockedApp(id: app.id) }
                                ),
                                showTrash: true,
                                onTrash: { session.removeCustomBlockedApp(id: app.id) }
                            )
                            if app.id != session.customBlockedApps.last?.id {
                                Divider().padding(.leading, DesignTokens.Spacing.md)
                            }
                        }
                    }
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                    .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
                }
                .padding(DesignTokens.Spacing.md)
            }
            .background(DesignTokens.screenBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
        }
    }

    private func blockRow(
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        showTrash: Bool = false,
        onTrash: (() -> Void)? = nil
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: showTrash ? "plus.circle" : "iphone")
                .foregroundStyle(DesignTokens.resolvedAccent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DesignTokens.Typography.headline)
                Text(subtitle)
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(DesignTokens.resolvedAccent)
            if showTrash, let onTrash {
                Button(action: onTrash) {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .padding(.vertical, 14)
    }
}

#Preview {
    BlocksView()
        .environmentObject(AppSessionCoordinator())
}
