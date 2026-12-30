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

/// Section d'un écran : en-tête facultatif (un album : titre, interprète,
/// pochette) et ses lignes.
struct CarSection {
  let header: CarItem?
  let items: [CarItem]

  init?(_ value: Any) {
    guard let map = value as? [String: Any] else { return nil }
    header = CarItem(value)
    items = (map["items"] as? [Any] ?? []).compactMap(CarItem.init)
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

  func sections(of id: String, completion: @escaping ([CarSection]) -> Void) {
    whenReady { [weak self] in
      self?.channel?.invokeMethod("sections", arguments: id) { result in
        completion((result as? [Any] ?? []).compactMap(CarSection.init))
      }
    }
  }

  /// Lance la lecture sans attendre Dart : le système n'aime pas qu'un
  /// gestionnaire de ligne tarde.
  func play(_ id: String) {
    whenReady { [weak self] in
      DispatchQueue.main.async { self?.channel?.invokeMethod("play", arguments: id) }
    }
  }

  private func whenReady(_ action: @escaping () -> Void) {
    if ready { action() } else { waiting.append(action) }
  }
}

/// Interface CarPlay : onglets Genres et Compositeurs, puis compositeurs
/// et albums (une section par album, morceaux en lignes). Pas de niveau
/// Artistes : CarPlay limite la profondeur des écrans d'une appli audio et
/// arrête l'appli au-delà (`clientExceededHierarchyDepthLimit`).
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
  /// Écrans empilés au-dessus des onglets, « À l'écoute » compris : la
  /// limite d'une appli audio est de cinq avec la racine.
  private static let maximumPushed = 4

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

  /// Nombre d'écrans au-dessus des onglets.
  private var pushed: Int {
    let roots = Set(tabs.map { ObjectIdentifier($0.template) })
    return (interfaceController?.templates ?? []).filter {
      !($0 is CPTabBarTemplate) && !roots.contains(ObjectIdentifier($0))
    }.count
  }

  private func load(_ id: String, into template: CPListTemplate) {
    CarPlayBridge.shared.sections(of: id) { [weak self, weak template] sections in
      guard let self, let template else { return }
      template.updateSections(self.listSections(sections))
      template.emptyViewTitleVariants = ["Aucun morceau"]
    }
  }

  /// Sections dans les limites du système (nombre de sections, de lignes).
  private func listSections(_ sections: [CarSection]) -> [CPListSection] {
    var remaining = Int(CPListTemplate.maximumItemCount)
    var result: [CPListSection] = []
    for section in sections.prefix(Int(CPListTemplate.maximumSectionCount)) {
      guard remaining > 0 else { break }
      let items = section.items.prefix(remaining).map(listItem)
      remaining -= items.count
      if let header = section.header {
        result.append(
          CPListSection(
            items: items, header: header.title, headerSubtitle: header.subtitle,
            headerImage: header.imagePath.flatMap { UIImage(contentsOfFile: $0) },
            headerButton: nil, sectionIndexTitle: nil))
      } else {
        result.append(CPListSection(items: items))
      }
    }
    return result
  }

  private func listItem(_ item: CarItem) -> CPListItem {
    let image = item.imagePath.flatMap { UIImage(contentsOfFile: $0) }
    let listItem = CPListItem(text: item.title, detailText: item.subtitle, image: image)
    listItem.accessoryType = item.playable ? .none : .disclosureIndicator
    listItem.handler = { [weak self] _, completion in
      self?.select(item)
      completion()
    }
    return listItem
  }

  private func select(_ item: CarItem) {
    guard let controller = interfaceController else { return }
    if item.playable {
      // L'écran « À l'écoute » d'abord, la lecture ensuite.
      if !(controller.topTemplate is CPNowPlayingTemplate) {
        if pushed >= Self.maximumPushed { controller.popTemplate(animated: false, completion: nil) }
        controller.pushTemplate(CPNowPlayingTemplate.shared, animated: true, completion: nil)
      }
      CarPlayBridge.shared.play(item.id)
      return
    }
    guard pushed < Self.maximumPushed - 1 else { return }
    let template = CPListTemplate(title: item.title, sections: [])
    template.emptyViewTitleVariants = ["Chargement…"]
    load(item.id, into: template)
    controller.pushTemplate(template, animated: true, completion: nil)
  }
}
