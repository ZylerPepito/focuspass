import SwiftUI

/// Named to avoid clashing with SwiftUI's `ProgressView`.
struct ProgressDashboardView: View {
    @EnvironmentObject private var session: AppSessionCoordinator

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Progress")
                        .font(.system(size: 32, weight: .heavy))

                    HStack(spacing: 12) {
                        statCard(title: "Streak", value: "\(session.currentStreak) days")
                        statCard(title: "Best streak", value: "\(session.bestStreak) days")
                    }

                    statCard(title: "Total sessions", value: "\(session.totalSessions)", wide: true)

                    weekdayCard

                    if !session.byKind.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("By type")
                                .font(DesignTokens.Typography.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            ForEach(session.byKind, id: \.0.rawValue) { kind, count in
                                Text("\(kind.title): \(count)")
                                    .font(DesignTokens.Typography.body)
                            }
                        }
                        .padding(16)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
                    }

                    Text("Recent")
                        .font(DesignTokens.Typography.caption.weight(.bold))
                        .foregroundStyle(.secondary)

                    if session.completionEvents.isEmpty {
                        Text("Complete a task to see history here.")
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 12)
                    } else {
                        ForEach(session.completionEvents.prefix(20)) { event in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(event.kind.title.uppercased())
                                    .font(DesignTokens.Typography.caption.weight(.bold))
                                    .foregroundStyle(DesignTokens.resolvedAccent)
                                Text(event.detail)
                                    .font(DesignTokens.Typography.body)
                                Text(event.ts.formatted(date: .abbreviated, time: .shortened))
                                    .font(DesignTokens.Typography.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .padding(DesignTokens.Spacing.md)
            }
            .background(DesignTokens.screenBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
        }
    }

    private var weekdayCard: some View {
        let rhythm = session.weekdayRhythm()
        let maxBar = max(1, rhythm.counts.max() ?? 1)
        return VStack(alignment: .leading, spacing: 8) {
            Text("Your weekly rhythm")
                .font(DesignTokens.Typography.headline)
            if rhythm.totalSessions > 0 {
                Text("Sessions by weekday - strongest on \(session.weekdayShortName(index: rhythm.peakIndex)).")
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(.secondary)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(Array(rhythm.counts.enumerated()), id: \.offset) { idx, count in
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(idx == rhythm.peakIndex ? DesignTokens.resolvedAccent : Color.gray.opacity(0.45))
                                .frame(height: max(6, CGFloat(count) / CGFloat(maxBar) * 70))
                            Text(session.weekdayShortName(index: idx))
                                .font(.caption2.weight(idx == rhythm.peakIndex ? .bold : .regular))
                                .foregroundStyle(idx == rhythm.peakIndex ? DesignTokens.resolvedAccent : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 98, alignment: .bottom)
                .padding(.top, 4)
            } else {
                Text("Complete more sessions to reveal your strongest focus days.")
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
    }

    private func statCard(title: String, value: String, wide: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(DesignTokens.Typography.caption.weight(.bold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.heavy))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(wide ? Color.gray.opacity(0.4) : DesignTokens.resolvedAccent)
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous))
    }
}

#Preview {
    ProgressDashboardView()
        .environmentObject(AppSessionCoordinator())
}
