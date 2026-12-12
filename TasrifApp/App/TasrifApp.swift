import SwiftUI

enum AppTab: Hashable {
    case course
    case book
    case practice
    case profile
}

@main
struct TasrifApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(store)
                .preferredColorScheme(store.appearanceMode.colorScheme)
                .tint(store.palette.accent)
        }
    }
}

struct MainTabView: View {
    @Environment(AppStore.self) private var store
    @State private var selectedTab: AppTab = .course
    @State private var bookLessonID: Int = 1

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Курс", systemImage: "map.fill", value: AppTab.course) {
                CoursePathView { lessonID in
                    bookLessonID = lessonID
                    selectedTab = .book
                }
            }

            Tab("Книга", systemImage: "book.pages.fill", value: AppTab.book) {
                BookReaderView(selectedLessonID: $bookLessonID)
            }

            Tab("Практика", systemImage: "dumbbell.fill", value: AppTab.practice) {
                PracticeHubView()
            }

            Tab("Профиль", systemImage: "person.crop.circle.fill", value: AppTab.profile) {
                SettingsProfileView()
            }
        }
        .onAppear {
            bookLessonID = store.lastReadLessonID
        }
    }
}
