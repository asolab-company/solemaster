import UIKit

@MainActor
enum AppOrientation {
  static private(set) var mask: UIInterfaceOrientationMask = .portrait

  static func setWebMode(_ enabled: Bool) {
    mask = enabled ? .allButUpsideDown : .portrait
    for scene in UIApplication.shared.connectedScenes {
      guard let scene = scene as? UIWindowScene,
        scene.activationState == .foregroundActive
      else { continue }
      for window in scene.windows {
        window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
      }
      scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
    }
  }
}

final class SoleMasterAppDelegate: NSObject, UIApplicationDelegate {
  func application(
    _ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?
  ) -> UIInterfaceOrientationMask {
    AppOrientation.mask
  }
}
