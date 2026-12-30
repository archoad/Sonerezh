import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sonerezh/src/ui/widgets/marquee_text.dart';

void main() {
  Widget host(String text, {bool disableAnimations = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: Center(child: SizedBox(width: 100, child: MarqueeText(text))),
      ),
    ),
  );

  double dx(WidgetTester tester) => tester
      .widget<Transform>(
        find.descendant(
          of: find.byType(MarqueeText),
          matching: find.byType(Transform),
        ),
      )
      .transform
      .getTranslation()
      .x;

  testWidgets('texte court : affiché tel quel, sans animation', (tester) async {
    await tester.pumpWidget(host('Adagio'));
    // Échouerait si une animation tournait sans fin.
    await tester.pumpAndSettle();
    expect(find.text('Adagio'), findsOneWidget);
  });

  testWidgets('texte trop long : défile jusqu’à la fin puis revient', (
    tester,
  ) async {
    const title = 'Concerto de Aranjuez - 01 - Allegro con spirito';
    await tester.pumpWidget(host(title));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    expect(dx(tester), 0);
    // Pause initiale, puis défilement vers la gauche.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(seconds: 2));
    expect(dx(tester), lessThan(0));
    // Assez longtemps pour un cycle complet : retour au début.
    var back = false;
    for (var i = 0; i < 900 && !back; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      back = dx(tester) == 0;
    }
    expect(back, isTrue);
  });

  testWidgets('animations désactivées : tronqué', (tester) async {
    await tester.pumpWidget(
      host('Concerto de Aranjuez - 01 - Allegro', disableAnimations: true),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.byType(Text));
    expect(text.overflow, TextOverflow.ellipsis);
  });
}
