import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sonerezh/src/catalog/catalog_database.dart';
import 'package:sonerezh/src/library/library_controller.dart';
import 'package:sonerezh/src/library/library_location.dart';

import '../support/id3_tag_builder.dart';

void main() {
  late Directory root;
  late CatalogDatabase db;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    root = Directory.systemTemp.createTempSync('sonerezh_ctrl_');
    db = CatalogDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void writeMp3(String relative) {
    File('${root.path}/$relative')
      ..createSync(recursive: true)
      ..writeAsBytesSync((Id3TagBuilder()..text('TIT2', relative)).build());
  }

  test('premier lancement : pas de dossier', () async {
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
    );
    await library.load();
    expect(library.root, isNull);
    expect(library.rootUnreadable, isFalse);
  });

  test('choisir un dossier le mémorise et lance l’analyse', () async {
    writeMp3('Bach/a.mp3');
    var changes = 0;
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
      onCatalogChanged: () => changes++,
    );
    await library.setRoot(root.path);

    expect(library.lastReport!.added, 1);
    expect(changes, greaterThan(0));
    expect(library.scanning, isFalse);

    final reloaded = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
    );
    await reloaded.load();
    expect(reloaded.root, root.path);

    final track = (await db.tracksFor(const BrowseFilter())).single.row;
    expect(
      reloaded.pathOf(track),
      '${root.path}${Platform.pathSeparator}Bach${Platform.pathSeparator}a.mp3',
    );
  });

  test('emplacement imposé (iOS) : créé au besoin, sans préférence', () async {
    final fixed = '${root.path}/Documents';
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
      location: _FixedLocation(fixed),
    );
    await library.load();
    expect(library.root, fixed);
    expect(Directory(fixed).existsSync(), isTrue);
    await library.scan();
    expect(library.lastReport!.scanned, 0);
  });

  test('accès refusé (Android), puis réglages et nouvel essai', () async {
    writeMp3('a.mp3');
    final location = _FixedLocation(
      root.path,
      status: AccessStatus.permanentlyDenied,
    );
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
      location: location,
    );
    await library.load();
    await library.scan();
    expect(library.access, AccessStatus.permanentlyDenied);
    expect(library.lastReport, isNull);

    location.status = AccessStatus.granted;
    await library.retryAccess();
    expect(location.settingsOpened, 1);
    expect(library.access, AccessStatus.granted);
    expect(library.lastReport!.added, 1);
  });

  test('retour dans l\'application : ne redemande jamais l\'accès', () async {
    writeMp3('a.mp3');
    final location = _FixedLocation(root.path, status: AccessStatus.denied);
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
      location: location,
    );
    await library.load();
    await library.scan();
    expect(location.requests, 1);

    await library.resume();
    expect(location.requests, 1);
    expect(library.lastReport, isNull);

    // Accordé dans les réglages : le retour suffit à analyser.
    location.status = AccessStatus.granted;
    await library.resume();
    expect(library.access, AccessStatus.granted);
    expect(library.lastReport!.added, 1);
  });

  test('dossier mémorisé devenu illisible', () async {
    await SharedPreferencesAsync().setString(
      'library.root',
      '${root.path}/absent',
    );
    final library = LibraryController(
      catalog: db,
      preferences: SharedPreferencesAsync(),
    );
    await library.load();
    // Détecté à l'analyse, lancée au démarrage (sous Android, le dossier est
    // illisible tant que l'autorisation n'est pas donnée).
    await library.scan();
    expect(library.rootUnreadable, isTrue);
    expect(library.lastReport, isNull);
  });
}

class _FixedLocation extends LibraryLocation {
  _FixedLocation(this.root, {this.status = AccessStatus.granted});

  final String root;
  AccessStatus status;
  var settingsOpened = 0;

  @override
  Future<String?> fixedRoot() async => root;

  var requests = 0;

  @override
  Future<AccessStatus> ensureAccess() async {
    requests++;
    return status;
  }

  @override
  Future<bool> hasAccess() async => status == AccessStatus.granted;

  @override
  Future<void> openSettings() async => settingsOpened++;
}
