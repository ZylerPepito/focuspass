import SwiftUI

struct PushupsSessionView: View {
    @EnvironmentObject private var session: AppSessionCoordinator
    @Environment(\.dismiss) private var dismiss
    @State private var reps = 0
    @State private var started = false
    @State private var targetText = "10"
    @State private var complete = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Push-ups")
                .font(DesignTokens.Typography.title)
            Text("Native camera pose counting can be added next. This placeholder preserves the flow and target logic.")
                .font(DesignTokens.Typography.body)
                .foregroundStyle(.secondary)

            HStack {
                Text("Target reps")
                    .font(DesignTokens.Typography.headline)
                Spacer()
                TextField("", text: $targetText)
                    .keyboardType(.numberPad)
                    .frame(width: 70)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 10)
                    .background(DesignTokens.inputBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .disabled(started)
            }

            RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                .fill(.black)
                .frame(height: 240)
                .overlay {
                    Text("Camera view placeholder")
                        .foregroundStyle(.white.opacity(0.6))
                }

            HStack {
                Text("Reps")
                    .font(DesignTokens.Typography.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(reps) / \(target)")
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundStyle(DesignTokens.resolvedAccent)
            }

            if !started {
                Button("Start set") {
                    reps = 0
                    complete = false
                    started = true
                }
                .buttonStyle(.borderedProminent)
                .tint(DesignTokens.resolvedAccent)
            } else if !complete {
                Button("Count rep") {
                    reps += 1
                    if reps >= target {
                        complete = true
                        session.logTaskComplete(kind: .pushups, detail: "\(reps) reps")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(DesignTokens.resolvedAccent)
            }

            if complete {
                Button("Close") { dismiss() }
                    .buttonStyle(.bordered)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(DesignTokens.screenBackground)
        .onAppear {
            targetText = "\(session.taskPrefs.pushupTargetReps)"
        }
    }

    private var target: Int {
        max(1, min(100, Int(targetText) ?? session.taskPrefs.pushupTargetReps))
    }
}

