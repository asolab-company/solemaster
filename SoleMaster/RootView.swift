import Combine
import SwiftUI

enum AppStage { case loading, onboarding, main }

struct AddTaskRoute: Identifiable {
    let id = UUID()
    let mode: AddTaskMode
}

struct DetailRoute: Identifiable {
    let id = UUID()
    let listID: UUID
}

struct RootView: View {
    @StateObject private var model = TasksModel()
    @StateObject private var reminder = ReminderManager()
    @AppStorage("onboarding_done") private var onboardingDone = false
    @State private var stage: AppStage = .loading

    var body: some View {
        Group {
            switch stage {
            case .loading:
                LoadingView { stage = onboardingDone ? .main : .onboarding }

            case .onboarding:
                OnboardingView {
                    onboardingDone = true
                    stage = .main
                }

            case .main:
                MainTabView()
            }
        }
        .environmentObject(model)
        .environmentObject(reminder)
        .preferredColorScheme(.dark)
        .tint(Theme.accent)
        .animation(.easeInOut, value: stage)
    }
}
