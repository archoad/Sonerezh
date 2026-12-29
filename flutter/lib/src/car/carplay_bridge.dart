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
      case 'children':
        final items = await library.children(call.arguments as String);
        return [for (final item in items) itemToMap(item)];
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
