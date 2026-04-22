import SwiftUI

struct TasksView: View {
    @EnvironmentObject private var session: AppSessionCoordinator
    @State private var pushupTarget = "10"
    @State private var breatheIn = "4"
    @State private var breatheHold = "4"
    @State private var breatheOut = "6"
    @State private var breatheCycles = "6"
    @State private var prefsSaved = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    Text("Tasks")
                        .font(.system(size: 32, weight: .heavy))
                    Text("Choose one focus task at a time. Starting a session from Home runs that task only.")
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(.secondary)

                    ForEach(AppSessionCoordinator.FocusTaskKind.allCases, id: \.rawValue) { task in
                        taskRow(task)
                    }

                    if session.activeTask != nil {
                        Button("Clear focus task") {
                            session.setActiveTask(nil)
                        }
                        .font(DesignTokens.Typography.headline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                    }

                    Text("Manage content")
                        .font(.title3.weight(.bold))
                    Text("Add, edit, or delete text and decks.")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(.secondary)

                    libraryCard

                    Text("Push-ups and breathing defaults")
                        .font(.title3.weight(.bold))
                    Text("Set target reps and breathing cycle timings.")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(.secondary)

                    prefsCard
                }
                .padding(DesignTokens.Spacing.md)
            }
            .background(DesignTokens.screenBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
            .onAppear(perform: loadPrefs)
        }
    }

    private func taskRow(_ task: AppSessionCoordinator.FocusTaskKind) -> some View {
        let isSelected = session.activeTask == task
        return Button {
            session.setActiveTask(task)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? DesignTokens.resolvedAccent : .gray)
                Image(systemName: task.symbolName)
                    .font(.headline)
                    .foregroundStyle(isSelected ? DesignTokens.resolvedAccent : .secondary)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(DesignTokens.Typography.headline)
                        .foregroundStyle(isSelected ? DesignTokens.resolvedAccent : .primary)
                    Text(task.subtitle)
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(14)
            .background(isSelected ? DesignTokens.resolvedAccent.opacity(0.08) : Color.white)
            .overlay {
                RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                    .stroke(isSelected ? DesignTokens.resolvedAccent : Color.clear, lineWidth: 1.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }

    private var libraryCard: some View {
        VStack(spacing: 0) {
            libraryRow("Readings library")
            Divider().padding(.leading, DesignTokens.Spacing.md)
            libraryRow("Typing library")
            Divider().padding(.leading, DesignTokens.Spacing.md)
            libraryRow("Flashcard decks")
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
    }

    private func libraryRow(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(DesignTokens.Typography.headline)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .padding(.vertical, 14)
    }

    private var prefsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Push-up target reps")
                .font(DesignTokens.Typography.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            numericField($pushupTarget)

            HStack(spacing: 10) {
                timedField(title: "Inhale (sec)", value: $breatheIn)
                timedField(title: "Hold (sec)", value: $breatheHold)
                timedField(title: "Exhale (sec)", value: $breatheOut)
            }

            Text("Cycles per session")
                .font(DesignTokens.Typography.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            numericField($breatheCycles)

            Button("Save defaults") {
                let next = AppSessionCoordinator.TaskPrefs(
                    pushupTargetReps: intValue(pushupTarget, fallback: 10),
                    breatheInSeconds: intValue(breatheIn, fallback: 4),
                    breatheHoldSeconds: intValue(breatheHold, fallback: 4),
                    breatheOutSeconds: intValue(breatheOut, fallback: 6),
                    breatheCycles: intValue(breatheCycles, fallback: 6)
                )
                session.saveTaskPrefs(next)
                loadPrefs()
                prefsSaved = true
            }
            .buttonStyle(.borderedProminent)
            .tint(DesignTokens.resolvedAccent)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 6)

            if prefsSaved {
                Text("Saved.")
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(.green)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
    }

    private func timedField(title: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(DesignTokens.Typography.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            numericField(value)
        }
    }

    private func numericField(_ value: Binding<String>) -> some View {
        TextField("", text: value)
            .keyboardType(.numberPad)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(DesignTokens.inputBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func loadPrefs() {
        pushupTarget = "\(session.taskPrefs.pushupTargetReps)"
        breatheIn = "\(session.taskPrefs.breatheInSeconds)"
        breatheHold = "\(session.taskPrefs.breatheHoldSeconds)"
        breatheOut = "\(session.taskPrefs.breatheOutSeconds)"
        breatheCycles = "\(session.taskPrefs.breatheCycles)"
    }

    private func intValue(_ raw: String, fallback: Int) -> Int {
        Int(raw) ?? fallback
    }
}

#Preview {
    TasksView()
        .environmentObject(AppSessionCoordinator())
}
