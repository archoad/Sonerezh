import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../util/natural_sort.dart';
import '../theme.dart';

/// Dessin représentant un genre musical.
enum GenreGlyph {
  piano,
  harpsichord,
  organ,
  trumpetAndOrgan,
  trumpet,
  clarinet,
  flute,
  guitar,
  harp,
  violin,
  cello,
  orchestra,
  opera,
  sacred,
  note,
  composer,
  performer,
  compilations,
}

/// Dessin et présence d'un orchestre (concertos) d'après les mots du genre.
({GenreGlyph glyph, bool concerto}) genreGlyphOf(String genre) {
  final g = foldText(genre);
  bool has(String pattern) => RegExp(pattern).hasMatch(g);
  final trumpet = has('trompette|trumpet');
  final organ = has(r'\b(orgues?|organ)\b');
  final glyph = trumpet && organ
      ? GenreGlyph.trumpetAndOrgan
      : trumpet
      ? GenreGlyph.trumpet
      : organ
      ? GenreGlyph.organ
      : has('clavecin|harpsichord')
      ? GenreGlyph.harpsichord
      : has('piano')
      ? GenreGlyph.piano
      : has('clarinet')
      ? GenreGlyph.clarinet
      : has('flute')
      ? GenreGlyph.flute
      : has('guitar')
      ? GenreGlyph.guitar
      : has(r'\b(harpe?s?)\b')
      ? GenreGlyph.harp
      : has('violoncelle|cello')
      ? GenreGlyph.cello
      : has('violon|violin|viole|cordes|quatuor|chambre')
      ? GenreGlyph.violin
      : has('sacre|relig|messe|gregorien|gospel')
      ? GenreGlyph.sacred
      : has('opera|choeur|choir|chorale|vocal|chant|lied')
      ? GenreGlyph.opera
      : has('orchestr|symphon')
      ? GenreGlyph.orchestra
      : GenreGlyph.note;
  return (
    glyph: glyph,
    concerto: has('concerto') && glyph != GenreGlyph.orchestra,
  );
}

/// Carré bleu nuit au dessin doré, dans l'esprit de l'icône de Sonerezh.
class GenreIcon extends StatelessWidget {
  const GenreIcon({super.key, required String this.genre, this.size = 52})
    : _glyph = null;

  /// Compositeur, quel qu'il soit : buste en perruque.
  const GenreIcon.composer({super.key, this.size = 52})
    : genre = null,
      _glyph = GenreGlyph.composer;

  /// Interprète, quel qu'il soit : chef d'orchestre et sa baguette.
  const GenreIcon.performer({super.key, this.size = 52})
    : genre = null,
      _glyph = GenreGlyph.performer;

  /// Compilations : pile de disques.
  const GenreIcon.compilations({super.key, this.size = 52})
    : genre = null,
      _glyph = GenreGlyph.compilations;

  static const _lightBlue = Color(0xFF123D86);

  final String? genre;
  final GenreGlyph? _glyph;

  /// Côté du carré ; `null` pour remplir la place disponible.
  final double? size;

  ({GenreGlyph glyph, bool concerto}) get _drawing {
    final fixed = _glyph;
    return fixed == null
        ? genreGlyphOf(genre ?? '')
        : (glyph: fixed, concerto: false);
  }

  /// Le dessin seul, sans le carré bleu, tracé en [color].
  Widget drawing(Color color) {
    final (:glyph, :concerto) = _drawing;
    return CustomPaint(
      size: Size.infinite,
      painter: _GlyphPainter(glyph, concerto, color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (:glyph, :concerto) = _drawing;
    return SizedBox.square(
      dimension: size,
      child: LayoutBuilder(
        builder: (context, constraints) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              math.min(constraints.biggest.shortestSide * 0.225, 20),
            ),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_lightBlue, sonerezhBlue],
            ),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _GlyphPainter(glyph, concerto, sonerezhGold),
          ),
        ),
      ),
    );
  }
}

/// Dessins au trait dans un carré de 100 unités.
class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.concerto, this.color)
    : _line = _stroke(color, 2.6),
      _thin = _stroke(color, 1.6),
      _fill = Paint()..color = color;

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final GenreGlyph glyph;
  final bool concerto;

  final Color color;
  final Paint _line;
  final Paint _thin;
  final Paint _fill;

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.concerto != concerto || old.color != color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100);
    if (concerto) {
      // Les pupitres de l'orchestre, en arc sous le soliste.
      _seats(canvas, const Offset(50, 36), 48, 7, 38, 142, 2);
      _placed(canvas, const Offset(50, 41), 0.8, 0, _draw);
    } else {
      _draw(canvas);
    }
  }

  /// Dessine [draw] réduit, tourné (degrés) et centré sur [center].
  void _placed(
    Canvas canvas,
    Offset center,
    double scale,
    double degrees,
    void Function(Canvas) draw,
  ) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(degrees * math.pi / 180)
      ..scale(scale)
      ..translate(-50, -50);
    // Même épaisseur de trait que les dessins en taille réelle.
    final (line, thin) = (_line.strokeWidth, _thin.strokeWidth);
    _line.strokeWidth = line / scale;
    _thin.strokeWidth = thin / scale;
    draw(canvas);
    _line.strokeWidth = line;
    _thin.strokeWidth = thin;
    canvas.restore();
  }

  /// [count] points sur un arc, d'un angle à l'autre (degrés).
  void _seats(
    Canvas canvas,
    Offset center,
    double radius,
    int count,
    double from,
    double to,
    double dot,
  ) {
    for (var i = 0; i < count; i++) {
      final a = (from + (to - from) * i / (count - 1)) * math.pi / 180;
      canvas.drawCircle(
        center + Offset(math.cos(a), math.sin(a)) * radius,
        dot,
        _fill,
      );
    }
  }

  void _draw(Canvas canvas) {
    switch (glyph) {
      case GenreGlyph.piano:
        _piano(canvas);
      case GenreGlyph.harpsichord:
        _harpsichord(canvas);
      case GenreGlyph.organ:
        _organ(canvas);
      case GenreGlyph.trumpetAndOrgan:
        _placed(canvas, const Offset(50, 37), 0.66, 0, _organ);
        _placed(canvas, const Offset(50, 74), 0.7, 0, _trumpet);
      case GenreGlyph.trumpet:
        _placed(canvas, const Offset(50, 50), 1, -18, _trumpet);
      case GenreGlyph.clarinet:
        _placed(canvas, const Offset(50, 50), 1, 40, _clarinet);
      case GenreGlyph.flute:
        _placed(canvas, const Offset(50, 50), 1, 50, _flute);
      case GenreGlyph.guitar:
        _placed(canvas, const Offset(50, 50), 1, 40, _guitar);
      case GenreGlyph.harp:
        _harp(canvas);
      case GenreGlyph.violin:
        _placed(canvas, const Offset(45, 51), 0.95, 25, _violin);
        canvas.drawLine(const Offset(80, 24), const Offset(68, 82), _thin);
      case GenreGlyph.cello:
        _placed(canvas, const Offset(50, 46), 0.95, 0, _violin);
        canvas
          ..drawLine(const Offset(50, 78), const Offset(50, 88), _line)
          ..drawLine(const Offset(20, 62), const Offset(80, 50), _thin);
      case GenreGlyph.orchestra:
        _placed(canvas, const Offset(50, 48), 0.8, 0, _orchestra);
      case GenreGlyph.opera:
        _mask(canvas);
      case GenreGlyph.sacred:
        _window(canvas);
      case GenreGlyph.note:
        _note(canvas);
      case GenreGlyph.composer:
        _composer(canvas);
      case GenreGlyph.performer:
        _performer(canvas);
      case GenreGlyph.compilations:
        _discs(canvas);
    }
  }

  void _piano(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromLTRBR(20, 28, 80, 72, const Radius.circular(5)),
      _line,
    );
    for (final x in const [35.0, 50.0, 65.0]) {
      canvas
        ..drawLine(Offset(x, 54), Offset(x, 71), _thin)
        ..drawRRect(
          RRect.fromLTRBR(x - 3.5, 29, x + 3.5, 54, const Radius.circular(2)),
          _fill,
        );
    }
  }

  /// Vu de dessus : caisse en aile, cordes et clavier.
  void _harpsichord(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(27, 80)
          ..lineTo(27, 24)
          ..quadraticBezierTo(27, 18, 33, 18)
          ..cubicTo(50, 18, 46, 46, 60, 50)
          ..quadraticBezierTo(73, 54, 73, 64)
          ..lineTo(73, 80)
          ..close(),
        _line,
      )
      ..drawLine(const Offset(27, 65), const Offset(73, 65), _thin)
      ..drawLine(const Offset(36, 28), const Offset(36, 57), _thin)
      ..drawLine(const Offset(45, 46), const Offset(45, 57), _thin);
    for (var x = 36.0; x < 70; x += 9.2) {
      canvas.drawLine(Offset(x, 66), Offset(x, 79), _thin);
    }
  }

  void _organ(Canvas canvas) {
    const pipes = [
      (22.0, 40.0),
      (36.0, 29.0),
      (50.0, 18.0),
      (64.0, 29.0),
      (78.0, 40.0),
    ];
    for (final (x, top) in pipes) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(x - 4.5, 62)
            ..lineTo(x - 4.5, top)
            ..lineTo(x + 4.5, top)
            ..lineTo(x + 4.5, 62)
            ..lineTo(x, 72)
            ..close(),
          _line,
        )
        ..drawLine(Offset(x - 3, 57), Offset(x + 3, 57), _thin);
    }
    canvas.drawLine(const Offset(16, 80), const Offset(84, 80), _line);
  }

  void _trumpet(Canvas canvas) {
    canvas
      // Embouchure, tube et pavillon.
      ..drawLine(const Offset(12, 40), const Offset(12, 50), _line)
      ..drawLine(const Offset(12, 45), const Offset(64, 45), _line)
      ..drawPath(
        Path()
          ..moveTo(64, 45)
          ..quadraticBezierTo(80, 44, 88, 30)
          ..lineTo(88, 60)
          ..quadraticBezierTo(80, 46, 64, 45)
          ..close(),
        _fill,
      )
      // Boucle de la coulisse.
      ..drawPath(
        Path()
          ..moveTo(64, 45)
          ..lineTo(66, 45)
          ..arcToPoint(const Offset(66, 63), radius: const Radius.circular(9))
          ..lineTo(30, 63)
          ..arcToPoint(const Offset(30, 45), radius: const Radius.circular(9)),
        _line,
      );
    for (final x in const [38.0, 48.0, 58.0]) {
      canvas
        ..drawLine(Offset(x, 36), Offset(x, 66), _line)
        ..drawLine(Offset(x - 2, 33), Offset(x + 2, 33), _line);
    }
  }

  void _clarinet(Canvas canvas) {
    canvas
      // Bec, corps et pavillon.
      ..drawPath(
        Path()
          ..moveTo(48, 6)
          ..lineTo(52, 6)
          ..lineTo(54, 20)
          ..lineTo(54, 76)
          ..quadraticBezierTo(55, 86, 62, 92)
          ..lineTo(38, 92)
          ..quadraticBezierTo(45, 86, 46, 76)
          ..lineTo(46, 20)
          ..close(),
        _line,
      )
      ..drawLine(const Offset(44, 22), const Offset(56, 22), _line)
      ..drawLine(const Offset(44, 52), const Offset(56, 52), _line)
      ..drawLine(const Offset(60, 34), const Offset(60, 46), _line)
      ..drawLine(const Offset(60, 60), const Offset(60, 72), _line);
    for (final y in const [31.0, 38.0, 45.0, 60.0, 67.0, 74.0]) {
      canvas.drawCircle(Offset(50, y), 1.6, _fill);
    }
  }

  void _flute(Canvas canvas) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(45, 4, 55, 96, const Radius.circular(4)),
        _line,
      )
      ..drawLine(const Offset(45, 30), const Offset(55, 30), _line)
      ..drawLine(const Offset(45, 78), const Offset(55, 78), _line)
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 19), width: 5, height: 8),
        _fill,
      );
    for (final y in const [39.0, 47.0, 55.0, 63.0, 71.0]) {
      canvas.drawCircle(Offset(56, y), 3, _fill);
    }
  }

  void _guitar(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(50, 44)
          ..cubicTo(62, 42, 68, 50, 63, 59)
          ..cubicTo(60, 64, 74, 68, 72, 80)
          ..cubicTo(70, 92, 60, 94, 50, 94)
          ..cubicTo(40, 94, 30, 92, 28, 80)
          ..cubicTo(26, 68, 40, 64, 37, 59)
          ..cubicTo(32, 50, 38, 42, 50, 44)
          ..close(),
        _line,
      )
      ..drawCircle(const Offset(50, 65), 6, _line)
      ..drawLine(const Offset(42, 82), const Offset(58, 82), _line)
      ..drawLine(const Offset(48, 43), const Offset(48, 14), _thin)
      ..drawLine(const Offset(52, 43), const Offset(52, 14), _thin)
      ..drawRRect(
        RRect.fromLTRBR(45, 2, 55, 15, const Radius.circular(2)),
        _fill,
      );
  }

  void _harp(Canvas canvas) {
    canvas
      // Colonne, console en crosse, caisse de résonance.
      ..drawPath(
        Path()
          ..moveTo(28, 82)
          ..lineTo(28, 22)
          ..cubicTo(38, 14, 44, 36, 58, 33)
          ..cubicTo(66, 31, 70, 24, 76, 26)
          ..lineTo(38, 82)
          ..close(),
        _line,
      )
      ..drawLine(const Offset(22, 84), const Offset(46, 84), _line);
    for (final (x, top, bottom) in const [
      (36.0, 25.0, 78.0),
      (44.0, 31.0, 70.0),
      (52.0, 35.0, 59.0),
      (60.0, 35.0, 47.0),
    ]) {
      canvas.drawLine(Offset(x, top), Offset(x, bottom), _thin);
    }
  }

  void _violin(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(50, 40)
          ..cubicTo(62, 38, 68, 46, 64, 54)
          ..cubicTo(57, 58, 57, 64, 65, 68)
          ..cubicTo(72, 78, 64, 88, 50, 87)
          ..cubicTo(36, 88, 28, 78, 35, 68)
          ..cubicTo(43, 64, 43, 58, 36, 54)
          ..cubicTo(32, 46, 38, 38, 50, 40)
          ..close(),
        _line,
      )
      ..drawLine(const Offset(50, 62), const Offset(50, 16), _line)
      ..drawCircle(const Offset(50, 13), 3, _fill)
      ..drawLine(const Offset(44, 20), const Offset(56, 20), _thin)
      ..drawLine(const Offset(44, 26), const Offset(56, 26), _thin)
      ..drawLine(const Offset(45, 71), const Offset(55, 71), _line)
      ..drawLine(const Offset(42, 62), const Offset(41, 74), _thin)
      ..drawLine(const Offset(58, 62), const Offset(59, 74), _thin);
  }

  /// Pupitres en demi-cercles devant le chef et sa baguette.
  void _orchestra(Canvas canvas) {
    const conductor = Offset(50, 74);
    _seats(canvas, conductor, 20, 4, 200, 340, 3);
    _seats(canvas, conductor, 35, 7, 193, 347, 3);
    _seats(canvas, conductor, 50, 9, 200, 340, 3);
    canvas
      ..drawLine(const Offset(38, 83), const Offset(62, 83), _line)
      ..drawCircle(conductor, 4.5, _fill);
  }

  void _mask(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(24, 24)
          ..quadraticBezierTo(50, 34, 76, 24)
          ..lineTo(76, 48)
          ..cubicTo(76, 68, 62, 80, 50, 84)
          ..cubicTo(38, 80, 24, 68, 24, 48)
          ..close(),
        _line,
      )
      ..drawPath(
        Path()
          ..moveTo(33, 46)
          ..quadraticBezierTo(39, 38, 45, 46),
        _line,
      )
      ..drawPath(
        Path()
          ..moveTo(55, 46)
          ..quadraticBezierTo(61, 38, 67, 46),
        _line,
      )
      ..drawPath(
        Path()
          ..moveTo(37, 57)
          ..quadraticBezierTo(50, 63, 63, 57)
          ..quadraticBezierTo(60, 72, 50, 73)
          ..quadraticBezierTo(40, 72, 37, 57)
          ..close(),
        _fill,
      );
  }

  /// Vitrail en ogive et croix.
  void _window(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(27, 84)
          ..lineTo(27, 46)
          ..quadraticBezierTo(29, 26, 50, 14)
          ..quadraticBezierTo(71, 26, 73, 46)
          ..lineTo(73, 84)
          ..close(),
        _line,
      )
      ..drawLine(const Offset(50, 32), const Offset(50, 74), _line)
      ..drawLine(const Offset(38, 46), const Offset(62, 46), _line);
  }

  /// Buste : perruque à rouleaux, visage, épaules et jabot.
  void _composer(Canvas canvas) {
    final wig = Path()
      ..moveTo(50, 11)
      ..cubicTo(64, 9, 73, 20, 72, 32)
      ..lineTo(72, 56)
      ..lineTo(28, 56)
      ..lineTo(28, 32)
      ..cubicTo(27, 20, 36, 9, 50, 11)
      ..close();
    var outline = wig;
    for (final x in const [28.0, 72.0]) {
      for (final y in const [34.0, 45.0, 56.0]) {
        outline = Path.combine(
          PathOperation.union,
          outline,
          Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 6.5)),
        );
      }
    }
    final face = Path()
      ..moveTo(37, 36)
      ..quadraticBezierTo(44, 34, 50, 27)
      ..quadraticBezierTo(56, 34, 63, 36)
      ..lineTo(63, 46)
      ..cubicTo(63, 57, 56, 63, 50, 63)
      ..cubicTo(44, 63, 37, 57, 37, 46)
      ..close();
    canvas
      ..drawPath(Path.combine(PathOperation.difference, outline, face), _line)
      ..drawPath(
        Path()
          ..moveTo(37, 46)
          ..cubicTo(37, 57, 44, 63, 50, 63)
          ..cubicTo(56, 63, 63, 57, 63, 46),
        _line,
      )
      ..drawPath(
        Path()
          ..moveTo(40, 71)
          ..cubicTo(28, 74, 18, 76, 18, 88)
          ..lineTo(82, 88)
          ..cubicTo(82, 76, 72, 74, 60, 71),
        _line,
      )
      ..drawPath(
        Path()
          ..moveTo(50, 67)
          ..lineTo(42, 82)
          ..quadraticBezierTo(46, 79, 50, 83)
          ..quadraticBezierTo(54, 79, 58, 82)
          ..close(),
        _fill,
      );
  }

  /// Chef en habit, baguette levée.
  void _performer(Canvas canvas) {
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(46, 27), width: 19, height: 23),
        _line,
      )
      // Épaules, bras gauche ouvert, bras droit levé.
      ..drawPath(
        Path()
          ..moveTo(28, 88)
          ..lineTo(29, 68)
          ..lineTo(15, 60)
          ..moveTo(15, 60)
          ..lineTo(19, 52)
          ..lineTo(34, 48)
          ..quadraticBezierTo(46, 44, 58, 48)
          ..lineTo(70, 55)
          ..lineTo(76, 38)
          ..lineTo(84, 41)
          ..lineTo(76, 66)
          ..lineTo(63, 65)
          ..lineTo(64, 88),
        _line,
      )
      ..drawLine(const Offset(80, 38), const Offset(66, 12), _thin)
      // Revers et nœud papillon.
      ..drawPath(
        Path()
          ..moveTo(37, 50)
          ..lineTo(46, 72)
          ..lineTo(55, 50),
        _thin,
      )
      ..drawPath(
        Path()
          ..moveTo(46, 52)
          ..lineTo(40, 48)
          ..lineTo(40, 56)
          ..lineTo(52, 48)
          ..lineTo(52, 56)
          ..close(),
        _fill,
      )
      ..drawCircle(const Offset(46, 78), 1.4, _fill);
  }

  void _discs(Canvas canvas) {
    const front = Offset(42, 56);
    for (final center in const [Offset(62, 40), Offset(52, 48)]) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 25),
        -math.pi * 0.78,
        math.pi * 1.06,
        false,
        _line,
      );
    }
    canvas
      ..drawCircle(front, 25, _line)
      ..drawCircle(front, 8, _line)
      ..drawCircle(front, 1.6, _fill);
  }

  void _note(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(38, 70)
          ..lineTo(38, 30)
          ..lineTo(70, 22)
          ..lineTo(70, 62),
        _line,
      )
      ..drawLine(const Offset(38, 40), const Offset(70, 32), _line)
      ..drawOval(
        Rect.fromCenter(center: const Offset(31, 71), width: 14, height: 10),
        _fill,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(63, 63), width: 14, height: 10),
        _fill,
      );
  }
}
