import Combine
import SwiftUI

enum AppStage: Equatable { case checking, loading, onboarding, main, web(URL) }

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
    @State private var stage: AppStage = .checking
    @State private var pastebinFinished = false

    var body: some View {
        Group {
            switch stage {
            case .checking:
                Color.black.ignoresSafeArea()

            case .loading:
                LoadingView {
                    stage = onboardingDone ? .main : .onboarding
                }

            case .onboarding:
                OnboardingView {
                    onboardingDone = true
                    stage = .main
                }

            case .main:
                MainTabView()

            case .web(let url):
                RemoteWebView(url: url)
            }
        }
        .environmentObject(model)
        .environmentObject(reminder)
        .preferredColorScheme(.dark)
        .tint(Theme.accent)
        .animation(.easeInOut, value: stage)
        .task {
            guard !pastebinFinished else { return }
            let webURL: URL?
            do {
                webURL = try await PastebinClient().destination()
            } catch {
                guard !Task.isCancelled else { return }
                webURL = nil
            }
            guard !Task.isCancelled else { return }
            pastebinFinished = true
            if let webURL {
                stage = .web(webURL)
            } else {
                stage = .loading
            }
        }
    }
}
