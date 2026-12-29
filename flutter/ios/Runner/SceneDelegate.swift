import Flutter
import UIKit

/// Écran du téléphone, branché sur le moteur partagé (`sharedEngine`).
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }
    let window = UIWindow(windowScene: windowScene)
    window.rootViewController = FlutterViewController(
      engine: sharedEngine, nibName: nil, bundle: nil)
    self.window = window
    window.makeKeyAndVisible()
  }
}
