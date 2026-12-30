import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';

import 'media_library.dart';

/// Pont vers l'interface CarPlay native (`ios/Runner/CarPlay.swift`), qui
/// présente l'arborescence de [MediaLibrary] comme Android Auto.
class CarPlayBridge {
  CarPlayBridge(this.library, {MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'io.archoad.sonerezh/carplay';

  final MediaLibrary library;
  final MethodChannel _channel;

  /// Répond aux demandes de CarPlay et lui signale que Dart est prêt.
  Future<void> start() async {
    _channel.setMethodCallHandler(_handle);
    await _invoke('ready');
  }

  /// Fait recharger les onglets (synchronisation, analyse terminées).
  Future<void> catalogChanged() => _invoke('catalogChanged');

  Future<Object?> _handle(MethodCall call) async {
    switch (call.method) {
      case 'sections':
        return sectionsOf(call.arguments as String);
      case 'play':
        await library.playFromId(call.arguments as String);
        return null;
    }
    throw MissingPluginException(call.method);
  }

  Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // Pas d'interface CarPlay (tests, autre plateforme).
    }
  }

  /// Contenu d'un écran : une section par album pour une liste d'albums
  /// (album et morceaux sur un seul niveau : CarPlay limite la profondeur
  /// des écrans), sinon une seule section sans en-tête.
  Future<List<Map<String, Object?>>> sectionsOf(String id) async {
    final groups = await library.albumGroups(id);
    if (groups == null) {
      return [
        {
          'items': [
            for (final item in await library.children(id)) itemToMap(item),
          ],
        },
      ];
    }
    return [
      for (final group in groups)
        {
          ...itemToMap(group.album),
          'items': [for (final track in group.tracks) itemToMap(track)],
        },
    ];
  }

  /// Élément transmis à Swift ; la pochette est un chemin de fichier.
  static Map<String, Object?> itemToMap(MediaItem item) {
    final art = item.artUri;
    return {
      'id': item.id,
      'title': item.title,
      'subtitle': item.artist,
      'playable': item.playable ?? false,
      'image': art != null && art.isScheme('file') ? art.toFilePath() : null,
    };
  }
}
