import Flutter
import UIKit

/// Moteur partagé par l'écran du téléphone et CarPlay : CarPlay peut lancer
/// l'appli sans ouvrir son interface sur le téléphone, et les deux doivent
/// voir le même état Dart (file de lecture, catalogue).
let sharedEngine = FlutterEngine(name: "sonerezh", project: nil, allowHeadlessExecution: true)

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    sharedEngine.run()
    GeneratedPluginRegistrant.register(with: sharedEngine)
    registerStorageChannel(sharedEngine)
    CarPlayBridge.shared.attach(to: sharedEngine.binaryMessenger)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Exclut un dossier de la sauvegarde iCloud : les morceaux téléchargés
  /// pour l'écoute hors ligne se retéléchargent depuis Navidrome.
  private func registerStorageChannel(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "SonerezhStorage") else { return }
    let channel = FlutterMethodChannel(
      name: "io.archoad.sonerezh/storage",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      var url = URL(fileURLWithPath: path, isDirectory: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      do {
        try url.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "backup", message: error.localizedDescription, details: nil))
      }
    }
  }
}
