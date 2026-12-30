import 'package:flutter_test/flutter_test.dart';
import 'package:sonerezh/src/ui/strings.dart';

void main() {
  test('durée d’un morceau, arrondie à la seconde comme Musique', () {
    expect(S.trackDuration(100598), '1:41');
    expect(S.trackDuration(512313), '8:32');
    expect(S.trackDuration(3725000), '1:02:05');
    expect(S.trackDuration(null), '');
  });

  test('durée et résumé d’un album', () {
    expect(S.albumDuration(52 * 60000), '52 min');
    expect(S.albumDuration(72 * 60000), '1 h 12 min');
    expect(S.albumDuration(120 * 60000), '2 h');
    expect(S.albumSummary(10, 52 * 60000), '10 morceaux, 52 min');
    expect(S.albumSummary(1, null), '1 morceau');
  });

  test('format et débit d’un morceau', () {
    expect(S.audioFormat('mp3', 320), 'MP3 320kbps');
    expect(S.audioFormat('flac', null), 'FLAC');
    expect(S.audioFormat(null, 128), '128kbps');
    expect(S.audioFormat(null, null), isNull);
  });
}
