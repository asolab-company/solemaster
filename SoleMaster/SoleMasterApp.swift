import SwiftUI

@main
struct SoleMasterApp: App {
    @UIApplicationDelegateAdaptor(SoleMasterAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
