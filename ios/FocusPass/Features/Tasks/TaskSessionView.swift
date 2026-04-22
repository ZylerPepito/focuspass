import SwiftUI

struct TaskSessionView: View {
    @EnvironmentObject private var session: AppSessionCoordinator
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let task = session.activeTask {
                    switch task {
                    case .breathe:
                        BreatheSessionView()
                    case .pushups:
                        PushupsSessionView()
                    case .reading:
                        GenericSessionView(
                            title: "Reading",
                            subtitle: "Read one passage from your library, then mark completion."
                        ) {
                            session.logTaskComplete(kind: .reading, detail: "Reading session complete")
                            dismiss()
                        }
                    case .writing:
                        GenericSessionView(
                            title: "Typing",
                            subtitle: "Type one selected passage, then mark completion."
                        ) {
                            session.logTaskComplete(kind: .writing, detail: "Typing session complete")
                            dismiss()
                        }
                    case .flashcards:
                        GenericSessionView(
                            title: "Flashcards",
                            subtitle: "Review one deck and mark completion."
                        ) {
                            session.logTaskComplete(kind: .flashcards, detail: "Flashcards session complete")
                            dismiss()
                        }
                    }
                } else {
                    ContentUnavailableView(
                        "No active task",
                        systemImage: "checkmark.circle",
                        description: Text("Choose a task in the Tasks tab before starting a focus session.")
                    )
                }
            }
            .navigationTitle("Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

private struct GenericSessionView: View {
    let title: String
    let subtitle: String
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .font(DesignTokens.Typography.title)
            Text(subtitle)
                .font(DesignTokens.Typography.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Mark complete", action: onComplete)
                .buttonStyle(.borderedProminent)
                .tint(DesignTokens.resolvedAccent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(24)
        .background(DesignTokens.screenBackground)
    }
}

