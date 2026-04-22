import Foundation
import SwiftData

// MARK: - Task domain

enum TaskKind: String, Codable, CaseIterable {
    case reading
    case writing
    case breathe
    case flashcards
    case movement
}

// MARK: - Block profile

@Model
final class BlockProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    /// Phase 1: serialize FamilyActivitySelection or tokens; placeholder for Phase 0.
    var selectionPlaceholder: String
    var ruleSummary: String
    var unlockMinutes: Int
    var isEnabled: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        selectionPlaceholder: String = "",
        ruleSummary: String = "Always on",
        unlockMinutes: Int = 10,
        isEnabled: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.selectionPlaceholder = selectionPlaceholder
        self.ruleSummary = ruleSummary
        self.unlockMinutes = unlockMinutes
        self.isEnabled = isEnabled
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - User-defined task

@Model
final class UserTask {
    @Attribute(.unique) var id: UUID
    var title: String
    var kindRaw: String
    var minimumDurationSeconds: Int?
    var minimumCharacterCount: Int?
    var targetReps: Int?
    var createdAt: Date

    var kind: TaskKind {
        get { TaskKind(rawValue: kindRaw) ?? .reading }
        set { kindRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        kind: TaskKind,
        minimumDurationSeconds: Int? = nil,
        minimumCharacterCount: Int? = nil,
        targetReps: Int? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.kindRaw = kind.rawValue
        self.minimumDurationSeconds = minimumDurationSeconds
        self.minimumCharacterCount = minimumCharacterCount
        self.targetReps = targetReps
        self.createdAt = createdAt
    }
}

// MARK: - Flashcards

@Model
final class FlashcardSet {
    @Attribute(.unique) var id: UUID
    var title: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Flashcard.flashcardSet)
    var cards: [Flashcard]

    init(id: UUID = UUID(), title: String, createdAt: Date = .now, cards: [Flashcard] = []) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.cards = cards
    }
}

@Model
final class Flashcard {
    @Attribute(.unique) var id: UUID
    var front: String
    var back: String
    var flashcardSet: FlashcardSet?

    init(id: UUID = UUID(), front: String, back: String) {
        self.id = id
        self.front = front
        self.back = back
    }
}

// MARK: - Sessions & progress

enum UnlockOutcome: String, Codable {
    case completed
    case fallbackTimer
    case overrideSkip
    case failed
}

@Model
final class UnlockSession {
    @Attribute(.unique) var id: UUID
    var startedAt: Date
    var endedAt: Date?
    var taskKindRaw: String
    var outcomeRaw: String
    var unlockMinutesGranted: Int
    var blockProfileId: UUID?

    var taskKind: TaskKind {
        get { TaskKind(rawValue: taskKindRaw) ?? .reading }
        set { taskKindRaw = newValue.rawValue }
    }

    var outcome: UnlockOutcome {
        get { UnlockOutcome(rawValue: outcomeRaw) ?? .failed }
        set { outcomeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        startedAt: Date = .now,
        endedAt: Date? = nil,
        taskKind: TaskKind,
        outcome: UnlockOutcome,
        unlockMinutesGranted: Int,
        blockProfileId: UUID? = nil
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.taskKindRaw = taskKind.rawValue
        self.outcomeRaw = outcome.rawValue
        self.unlockMinutesGranted = unlockMinutesGranted
        self.blockProfileId = blockProfileId
    }
}

@Model
final class OverrideEvent {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var reason: String
    var blockProfileId: UUID?

    init(id: UUID = UUID(), createdAt: Date = .now, reason: String, blockProfileId: UUID? = nil) {
        self.id = id
        self.createdAt = createdAt
        self.reason = reason
        self.blockProfileId = blockProfileId
    }
}

@Model
final class DailyProgress {
    @Attribute(.unique) var id: UUID
    /// Calendar-day key in `yyyy-MM-dd` (local timezone) for simple MVP queries.
    var dayKey: String
    var tasksCompleted: Int
    var estimatedMinutesRegained: Int
    var streakCount: Int

    init(
        id: UUID = UUID(),
        dayKey: String,
        tasksCompleted: Int = 0,
        estimatedMinutesRegained: Int = 0,
        streakCount: Int = 0
    ) {
        self.id = id
        self.dayKey = dayKey
        self.tasksCompleted = tasksCompleted
        self.estimatedMinutesRegained = estimatedMinutesRegained
        self.streakCount = streakCount
    }
}
