import SwiftUI

struct BreatheSessionView: View {
    @EnvironmentObject private var session: AppSessionCoordinator
    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase = .inhale
    @State private var cycleIndex = 0
    @State private var secondsLeft = 0
    @State private var running = false
    @State private var scale: CGFloat = 0.4
    @State private var done = false

    enum Phase {
        case inhale
        case hold
        case exhale

        var title: String {
            switch self {
            case .inhale: return "Breathe in"
            case .hold: return "Hold"
            case .exhale: return "Breathe out"
            }
        }

        var hint: String {
            switch self {
            case .inhale: return "Fill your lungs slowly"
            case .hold: return "Stay soft and steady"
            case .exhale: return "Let it go, ease out"
            }
        }
    }

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.08, blue: 0.14).ignoresSafeArea()
            VStack(spacing: 16) {
                if !running && !done {
                    Text("Breathe")
                        .font(.system(size: 34, weight: .heavy))
                        .foregroundStyle(.white)
                    Text("Guided in -> hold -> out. Timing uses your task defaults.")
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                    Text("\(session.taskPrefs.breatheInSeconds)s in · \(session.taskPrefs.breatheHoldSeconds)s hold · \(session.taskPrefs.breatheOutSeconds)s out")
                        .foregroundStyle(.white.opacity(0.9))
                    Text("\(session.taskPrefs.breatheCycles) cycles")
                        .foregroundStyle(.white.opacity(0.75))
                    Button("Begin session") {
                        start()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(DesignTokens.resolvedAccent)
                } else if done {
                    Text("Session complete")
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundStyle(.white)
                    Text("Nice work. Carry that calm into your next focus block.")
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                    Button("Close") { dismiss() }
                        .buttonStyle(.borderedProminent)
                        .tint(DesignTokens.resolvedAccent)
                } else {
                    Text("Cycle \(cycleIndex + 1) / \(session.taskPrefs.breatheCycles)")
                        .foregroundStyle(.white.opacity(0.75))
                    Text(phase.title)
                        .font(.system(size: 34, weight: .heavy))
                        .foregroundStyle(.white)
                    Text(phase.hint)
                        .font(DesignTokens.Typography.body)
                        .foregroundStyle(.white.opacity(0.8))
                    Text("\(secondsLeft)s")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    HStack(spacing: 8) {
                        dot(on: phase == .inhale)
                        dot(on: phase == .hold)
                        dot(on: phase == .exhale)
                    }

                    Circle()
                        .fill(DesignTokens.resolvedAccent.opacity(0.35))
                        .frame(width: 220, height: 220)
                        .overlay {
                            Circle()
                                .stroke(DesignTokens.resolvedAccent.opacity(0.75), lineWidth: 3)
                        }
                        .scaleEffect(scale)
                        .animation(.easeInOut(duration: 0.45), value: scale)

                    Text("Follow the circle as your breath flows.")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding(24)
        }
    }

    private func dot(on: Bool) -> some View {
        Circle()
            .fill(on ? DesignTokens.resolvedAccent : Color.white.opacity(0.25))
            .frame(width: 10, height: 10)
    }

    private func start() {
        running = true
        done = false
        Task {
            for cycle in 0..<session.taskPrefs.breatheCycles {
                cycleIndex = cycle
                if await runPhase(.inhale, seconds: session.taskPrefs.breatheInSeconds, targetScale: 1.0) { return }
                if session.taskPrefs.breatheHoldSeconds > 0 {
                    if await runPhase(.hold, seconds: session.taskPrefs.breatheHoldSeconds, targetScale: 1.0) { return }
                }
                if await runPhase(.exhale, seconds: session.taskPrefs.breatheOutSeconds, targetScale: 0.4) { return }
            }
            session.logTaskComplete(
                kind: .breathe,
                detail: "\(session.taskPrefs.breatheCycles)x \(session.taskPrefs.breatheInSeconds)-\(session.taskPrefs.breatheHoldSeconds)-\(session.taskPrefs.breatheOutSeconds)s"
            )
            running = false
            done = true
        }
    }

    private func runPhase(_ newPhase: Phase, seconds: Int, targetScale: CGFloat) async -> Bool {
        await MainActor.run {
            phase = newPhase
            secondsLeft = max(0, seconds)
            scale = targetScale
        }
        guard seconds > 0 else { return false }
        for second in stride(from: seconds, through: 1, by: -1) {
            await MainActor.run {
                secondsLeft = second
            }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if Task.isCancelled { return true }
        }
        await MainActor.run { secondsLeft = 0 }
        return false
    }
}

