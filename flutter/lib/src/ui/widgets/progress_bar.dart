import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../theme.dart';

/// Barre de progression déplaçable, avec position et durée.
class ProgressBar extends StatefulWidget {
  const ProgressBar({super.key});

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    final theme = Theme.of(context);
    final timeStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.secondaryText,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return StreamBuilder<Duration>(
      stream: player.positionStream,
      builder: (context, snapshot) {
        final duration = player.duration ?? Duration.zero;
        final total = duration.inMilliseconds.toDouble();
        final position = snapshot.data ?? Duration.zero;
        final value =
            _dragging ??
            (total <= 0
                ? 0.0
                : position.inMilliseconds.clamp(0, total) / total);
        return Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                _format(Duration(milliseconds: (value * total).round())),
                style: timeStyle,
                textAlign: TextAlign.right,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Slider(
                  value: value.toDouble(),
                  onChanged: total <= 0
                      ? null
                      : (v) => setState(() => _dragging = v),
                  onChangeEnd: total <= 0
                      ? null
                      : (v) async {
                          await player.seek(
                            Duration(milliseconds: (v * total).round()),
                          );
                          if (mounted) setState(() => _dragging = null);
                        },
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: Text(_format(duration), style: timeStyle),
            ),
          ],
        );
      },
    );
  }

  static String _format(Duration d) {
    final s = d.inSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = (s % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$sec' : '$m:$sec';
  }
}
