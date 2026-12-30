import 'package:material_ui/material_ui.dart';

/// Texte sur une ligne qui, s'il dépasse la largeur disponible, défile
/// lentement jusqu'à sa fin puis revient, avec une pause à chaque bout.
/// Sans animation (réglage d'accessibilité), il est tronqué.
class MarqueeText extends StatefulWidget {
  const MarqueeText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  static const _speed = 30.0; // pixels par seconde
  static const _pause = Duration(milliseconds: 1800);

  late final _controller = AnimationController(vsync: this);
  double _overflow = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Cycle aller-retour : pause, défilement, pause, retour.
  void _run(double overflow) {
    if (overflow == _overflow && _controller.isAnimating) return;
    setState(() => _overflow = overflow);
    final scroll = Duration(milliseconds: (overflow / _speed * 1000).round());
    _controller
      ..duration = _pause * 2 + scroll * 2
      ..repeat();
  }

  double _offset(double t) {
    final total = _controller.duration?.inMilliseconds ?? 0;
    if (total == 0 || _overflow <= 0) return 0;
    final pause = _pause.inMilliseconds / total;
    final scroll = (1 - 2 * pause) / 2;
    final double p;
    if (t < pause) {
      p = 0;
    } else if (t < pause + scroll) {
      p = (t - pause) / scroll;
    } else if (t < 2 * pause + scroll) {
      p = 1;
    } else {
      p = 1 - (t - 2 * pause - scroll) / scroll;
    }
    return -_overflow * Curves.easeInOut.transform(p.clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final overflow = painter.width - constraints.maxWidth;
        final height = painter.height;
        painter.dispose();
        final animate = !MediaQuery.disableAnimationsOf(context);
        if (overflow <= 0 || !animate) {
          if (_controller.isAnimating) _controller.stop();
          _overflow = 0;
          return Text(
            widget.text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        }
        if (overflow != _overflow || !_controller.isAnimating) {
          // Démarrer l'animation notifie ses auditeurs : pas pendant build.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _run(overflow);
          });
        }
        return ClipRect(
          child: SizedBox(
            width: constraints.maxWidth,
            height: height,
            child: OverflowBox(
              alignment: AlignmentDirectional.centerStart,
              maxWidth: double.infinity,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_offset(_controller.value), 0),
                  child: child,
                ),
                child: Text(widget.text, style: style, maxLines: 1),
              ),
            ),
          ),
        );
      },
    );
  }
}
