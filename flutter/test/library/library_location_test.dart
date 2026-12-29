import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/library/library_location.dart';

void main() {
  test('dossier Musique de l’utilisateur Android courant', () {
    expect(
      AndroidLibraryLocation.musicDirectoryOf(
        '/storage/emulated/10/Android/data/io.archoad.sonerezh/files',
      ),
      '/storage/emulated/10/Music',
    );
    expect(
      AndroidLibraryLocation.musicDirectoryOf(
        '/storage/emulated/0/Android/data/io.archoad.sonerezh/files',
      ),
      '/storage/emulated/0/Music',
    );
    expect(
      AndroidLibraryLocation.musicDirectoryOf(null),
      '/storage/emulated/0/Music',
    );
  });
}
