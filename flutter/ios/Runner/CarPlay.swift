import CarPlay
import Flutter
import UIKit

/// Élément de l'arborescence fourni par Dart (`MediaLibrary`).
struct CarItem {
  let id: String
  let title: String
  let subtitle: String?
  let playable: Bool
  let imagePath: String?

  init?(_ value: Any) {
    guard let map = value as? [String: Any],
      let id = map["id"] as? String,
      let title = map["title"] as? String
    else { return nil }
    self.id = id
    self.title = title
    subtitle = map["subtitle"] as? String
    playable = map["playable"] as? Bool ?? false
    imagePath = map["image"] as? String
  }
}

/// Canal vers `lib/src/car/carplay_bridge.dart`. Les demandes attendent que
/// Dart ait signalé `ready` : CarPlay peut se connecter avant la fin du
/// démarrage de l'appli.
final class CarPlayBridge {
  static let shared = CarPlayBridge()

  private var channel: FlutterMethodChannel?
  private var ready = false
  private var waiting: [() -> Void] = []

  /// Appelé quand le catalogue a changé (synchronisation Navidrome, analyse).
  var onCatalogChanged: (() -> Void)?

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "io.archoad.sonerezh/carplay", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      switch call.method {
      case "ready":
        self.ready = true
        let pending = self.waiting
        self.waiting = []
        pending.forEach { $0() }
        result(nil)
      case "catalogChanged":
        self.onCatalogChanged?()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  func children(of id: String, completion: @escaping ([CarItem]) -> Void) {
    whenReady { [weak self] in
      self?.channel?.invokeMethod("children", arguments: id) { result in
        completion((result as? [Any] ?? []).compactMap(CarItem.init))
      }
    }
  }

  func play(_ id: String, completion: @escaping () -> Void) {
    whenReady { [weak self] in
      self?.channel?.invokeMethod("play", arguments: id) { _ in completion() }
    }
  }

  private func whenReady(_ action: @escaping () -> Void) {
    if ready { action() } else { waiting.append(action) }
  }
}

/// Interface CarPlay : onglets Genres, Compositeurs, Artistes, puis la
/// chaîne du navigateur jusqu'aux morceaux (comme Android Auto).
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
  private var interfaceController: CPInterfaceController?
  private var tabs: [(id: String, template: CPListTemplate)] = []

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didConnect interfaceController: CPInterfaceController
  ) {
    self.interfaceController = interfaceController
    tabs = [
      ("genres", "Genres", "music.note.list"),
      ("composers", "Compositeurs", "music.quarternote.3"),
      ("artists", "Artistes", "person.2"),
    ].map { id, title, symbol in
      let template = CPListTemplate(title: title, sections: [])
      template.tabTitle = title
      template.tabImage = UIImage(systemName: symbol)
      template.emptyViewTitleVariants = ["Chargement…"]
      return (id, template)
    }
    tabs.forEach { load($0.id, into: $0.template) }
    CarPlayBridge.shared.onCatalogChanged = { [weak self] in
      self?.tabs.forEach { self?.load($0.id, into: $0.template) }
    }
    interfaceController.setRootTemplate(
      CPTabBarTemplate(templates: tabs.map(\.template)), animated: false, completion: nil)
  }

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didDisconnectInterfaceController interfaceController: CPInterfaceController
  ) {
    self.interfaceController = nil
    CarPlayBridge.shared.onCatalogChanged = nil
  }

  private func load(_ id: String, into template: CPListTemplate) {
    CarPlayBridge.shared.children(of: id) { [weak self, weak template] items in
      guard let self, let template else { return }
      let limited = items.prefix(CPListTemplate.maximumItemCount)
      template.updateSections([CPListSection(items: limited.map(self.listItem))])
      template.emptyViewTitleVariants = ["Aucun morceau"]
    }
  }

  private func listItem(_ item: CarItem) -> CPListItem {
    let image = item.imagePath.flatMap { UIImage(contentsOfFile: $0) }
    let listItem = CPListItem(text: item.title, detailText: item.subtitle, image: image)
    listItem.accessoryType = item.playable ? .none : .disclosureIndicator
    listItem.handler = { [weak self] _, completion in
      guard let self else { return completion() }
      self.select(item, completion: completion)
    }
    return listItem
  }

  private func select(_ item: CarItem, completion: @escaping () -> Void) {
    guard let controller = interfaceController else { return completion() }
    if item.playable {
      // L'écran « À l'écoute » d'abord, la lecture ensuite.
      let play = { CarPlayBridge.shared.play(item.id) { completion() } }
      if controller.topTemplate is CPNowPlayingTemplate {
        play()
      } else {
        controller.pushTemplate(CPNowPlayingTemplate.shared, animated: true) { _, _ in play() }
      }
      return
    }
    let template = CPListTemplate(title: item.title, sections: [])
    template.emptyViewTitleVariants = ["Chargement…"]
    load(item.id, into: template)
    controller.pushTemplate(template, animated: true) { _, _ in completion() }
  }
}
