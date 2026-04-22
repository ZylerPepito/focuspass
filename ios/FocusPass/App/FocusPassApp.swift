import SwiftData
import SwiftUI

@main
struct FocusPassApp: App {
    @StateObject private var sessionCoordinator = AppSessionCoordinator()

    private static let modelContainer: ModelContainer = {
        let schema = Schema([
            BlockProfile.self,
            UserTask.self,
            FlashcardSet.self,
            Flashcard.self,
            UnlockSession.self,
            OverrideEvent.self,
            DailyProgress.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("FocusPass: could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(sessionCoordinator)
        }
        .modelContainer(Self.modelContainer)
    }
}
