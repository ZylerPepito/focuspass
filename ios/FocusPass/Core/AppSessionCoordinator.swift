import Combine
import Foundation

final class AppSessionCoordinator: ObservableObject {
    enum FocusTaskKind: String, CaseIterable, Codable {
        case pushups
        case reading
        case writing
        case breathe
        case flashcards

        var title: String {
            switch self {
            case .pushups: return "Push-ups"
            case .reading: return "Reading"
            case .writing: return "Typing"
            case .breathe: return "Breathe"
            case .flashcards: return "Flashcards"
            }
        }

        var subtitle: String {
            switch self {
            case .pushups: return "Form-based rep counting"
            case .reading: return "Random passage from your library"
            case .writing: return "Random passage from your library"
            case .breathe: return "Guided inhale, hold, exhale"
            case .flashcards: return "Random deck you imported"
            }
        }

        var symbolName: String {
            switch self {
            case .pushups: return "figure.strengthtraining.traditional"
            case .reading: return "book.fill"
            case .writing: return "keyboard"
            case .breathe: return "wind"
            case .flashcards: return "rectangle.stack.fill"
            }
        }
    }

    enum GatePhase: Equatable {
        case idle
        case gatePresented(blockedAppLabel: String)
        case taskRunning(taskTitle: String)
        case unlockActive(until: Date)
    }

    struct TaskPrefs: Codable {
        var pushupTargetReps: Int = 10
        var breatheInSeconds: Int = 4
        var breatheHoldSeconds: Int = 4
        var breatheOutSeconds: Int = 6
        var breatheCycles: Int = 6
    }

    struct CustomBlockedApp: Identifiable, Codable, Equatable {
        var id: String
        var label: String
    }

    struct CompletionEvent: Identifiable, Codable {
        var id: UUID = UUID()
        var ts: Date
        var kind: FocusTaskKind
        var detail: String
    }

    struct WeekdayRhythm {
        var counts: [Int]
        var peakIndex: Int
        var totalSessions: Int
    }

    private enum StorageKey {
        static let selectedTab = "focuspass.selectedTab"
        static let activeTask = "focuspass.activeTask"
        static let blockedPresetIds = "focuspass.blockedPresetIds"
        static let blockedCustomIds = "focuspass.blockedCustomIds"
        static let customBlockedApps = "focuspass.customBlockedApps"
        static let taskPrefs = "focuspass.taskPrefs"
        static let completionEvents = "focuspass.completionEvents"
    }

    enum Tab: String, Codable {
        case home
        case tasks
        case blocks
        case progress
    }

    struct PresetApp: Identifiable {
        let id: String
        let label: String
        let hint: String
    }

    static let presetApps: [PresetApp] = [
        .init(id: "instagram", label: "Instagram", hint: "Short videos and social loops"),
        .init(id: "youtube", label: "YouTube", hint: "Long autoplay sessions"),
        .init(id: "tiktok", label: "TikTok", hint: "Rapid scrolling"),
        .init(id: "x", label: "X / Twitter", hint: "News and feed refresh"),
        .init(id: "reddit", label: "Reddit", hint: "Infinite communities"),
        .init(id: "discord", label: "Discord", hint: "Chat and pings"),
        .init(id: "mail", label: "Email", hint: "Reactive inbox checking"),
    ]

    @Published var gatePhase: GatePhase = .idle
    @Published var selectedTab: Tab = .home
    @Published var activeTask: FocusTaskKind?
    @Published var blockedPresetIds: Set<String> = []
    @Published var blockedCustomIds: Set<String> = []
    @Published var customBlockedApps: [CustomBlockedApp] = []
    @Published var taskPrefs: TaskPrefs = .init()
    @Published var completionEvents: [CompletionEvent] = []

    init() {
        loadPersistedState()
    }

    /// Demo transition for UI preview; replace with real events from Screen Time / deep links.
    func simulateGate(for appName: String) {
        gatePhase = .gatePresented(blockedAppLabel: appName)
    }

    func clearGate() {
        gatePhase = .idle
    }

    func setActiveTask(_ task: FocusTaskKind?) {
        activeTask = task
        persist()
    }

    func togglePresetBlockedApp(id: String) {
        if blockedPresetIds.contains(id) {
            blockedPresetIds.remove(id)
        } else {
            blockedPresetIds.insert(id)
        }
        persist()
    }

    func addCustomBlockedApp(label: String) {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        customBlockedApps.append(.init(id: "custom-\(Int(Date().timeIntervalSince1970))", label: trimmed))
        customBlockedApps.sort { $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending }
        persist()
    }

    func removeCustomBlockedApp(id: String) {
        customBlockedApps.removeAll { $0.id == id }
        blockedCustomIds.remove(id)
        persist()
    }

    func toggleCustomBlockedApp(id: String) {
        if blockedCustomIds.contains(id) {
            blockedCustomIds.remove(id)
        } else {
            blockedCustomIds.insert(id)
        }
        persist()
    }

    func blockedAppSummary(maxItems: Int = 4) -> String {
        let presetLabels = Self.presetApps
            .filter { blockedPresetIds.contains($0.id) }
            .map(\.label)
        let customLabels = customBlockedApps
            .filter { blockedCustomIds.contains($0.id) }
            .map(\.label)
        let labels = (presetLabels + customLabels)
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        guard !labels.isEmpty else { return "None selected" }
        let sliced = labels.prefix(maxItems)
        let suffix = labels.count > maxItems ? " +\(labels.count - maxItems)" : ""
        return sliced.joined(separator: " · ") + suffix
    }

    func saveTaskPrefs(_ prefs: TaskPrefs) {
        taskPrefs = TaskPrefs(
            pushupTargetReps: clamp(prefs.pushupTargetReps, min: 1, max: 100),
            breatheInSeconds: clamp(prefs.breatheInSeconds, min: 2, max: 20),
            breatheHoldSeconds: clamp(prefs.breatheHoldSeconds, min: 0, max: 30),
            breatheOutSeconds: clamp(prefs.breatheOutSeconds, min: 2, max: 30),
            breatheCycles: clamp(prefs.breatheCycles, min: 1, max: 50)
        )
        persist()
    }

    func logTaskComplete(kind: FocusTaskKind, detail: String) {
        completionEvents.insert(.init(ts: .now, kind: kind, detail: detail), at: 0)
        completionEvents = Array(completionEvents.prefix(100))
        persist()
    }

    var currentStreak: Int {
        let days = uniqueCompletionDays()
        guard let latest = days.last else { return 0 }
        var streak = 1
        var cursor = latest
        for i in stride(from: days.count - 2, through: 0, by: -1) {
            let day = days[i]
            if let prev = Calendar.current.date(byAdding: .day, value: -1, to: cursor), Calendar.current.isDate(day, inSameDayAs: prev) {
                streak += 1
                cursor = day
            } else {
                break
            }
        }
        return streak
    }

    var bestStreak: Int {
        let days = uniqueCompletionDays()
        guard !days.isEmpty else { return 0 }
        var best = 1
        var run = 1
        for i in 1..<days.count {
            if let prevPlus = Calendar.current.date(byAdding: .day, value: 1, to: days[i - 1]), Calendar.current.isDate(days[i], inSameDayAs: prevPlus) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
        }
        return best
    }

    var totalSessions: Int { completionEvents.count }

    var byKind: [(FocusTaskKind, Int)] {
        let grouped = Dictionary(grouping: completionEvents, by: \.kind).mapValues(\.count)
        return grouped.sorted { $0.value > $1.value }
    }

    func weekdayRhythm() -> WeekdayRhythm {
        var counts = Array(repeating: 0, count: 7)
        for event in completionEvents {
            counts[Calendar.current.component(.weekday, from: event.ts) - 1] += 1
        }
        let total = counts.reduce(0, +)
        let peak = counts.enumerated().max(by: { $0.element < $1.element })?.offset ?? 0
        return .init(counts: counts, peakIndex: peak, totalSessions: total)
    }

    func weekdayShortName(index: Int) -> String {
        let labels = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        guard labels.indices.contains(index) else { return "" }
        return labels[index]
    }

    private func uniqueCompletionDays() -> [Date] {
        let startOfDays = Set(completionEvents.map { Calendar.current.startOfDay(for: $0.ts) })
        return startOfDays.sorted()
    }

    private func persist() {
        let defaults = UserDefaults.standard
        defaults.set(selectedTab.rawValue, forKey: StorageKey.selectedTab)
        defaults.set(activeTask?.rawValue, forKey: StorageKey.activeTask)
        defaults.set(Array(blockedPresetIds), forKey: StorageKey.blockedPresetIds)
        defaults.set(Array(blockedCustomIds), forKey: StorageKey.blockedCustomIds)
        defaults.set(encode(customBlockedApps), forKey: StorageKey.customBlockedApps)
        defaults.set(encode(taskPrefs), forKey: StorageKey.taskPrefs)
        defaults.set(encode(completionEvents), forKey: StorageKey.completionEvents)
    }

    private func loadPersistedState() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: StorageKey.selectedTab), let tab = Tab(rawValue: raw) {
            selectedTab = tab
        }
        if let raw = defaults.string(forKey: StorageKey.activeTask) {
            activeTask = FocusTaskKind(rawValue: raw)
        }
        blockedPresetIds = Set(defaults.stringArray(forKey: StorageKey.blockedPresetIds) ?? [])
        blockedCustomIds = Set(defaults.stringArray(forKey: StorageKey.blockedCustomIds) ?? [])
        customBlockedApps = decode([CustomBlockedApp].self, from: defaults.string(forKey: StorageKey.customBlockedApps)) ?? []
        taskPrefs = decode(TaskPrefs.self, from: defaults.string(forKey: StorageKey.taskPrefs)) ?? .init()
        completionEvents = decode([CompletionEvent].self, from: defaults.string(forKey: StorageKey.completionEvents)) ?? []
    }

    private func encode<T: Codable>(_ value: T) -> String? {
        guard let data = try? JSONEncoder().encode(value) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func decode<T: Codable>(_ type: T.Type, from raw: String?) -> T? {
        guard let raw, let data = raw.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func clamp(_ value: Int, min: Int, max: Int) -> Int {
        Swift.max(min, Swift.min(max, value))
    }
}
