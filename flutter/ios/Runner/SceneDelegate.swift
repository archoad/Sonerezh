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
    let controller = FlutterViewController(
      engine: sharedEngine, nibName: nil, bundle: nil)
    // Garde l'écran de démarrage jusqu'à la première image de Flutter (pas
    // automatique avec un moteur partagé).
    controller.loadDefaultSplashScreenView()
    window.rootViewController = controller
    self.window = window
    window.makeKeyAndVisible()
  }
}
