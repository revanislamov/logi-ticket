import 'package:material_ui/material_ui.dart';

import '../theme/logi_colors.dart';
import '../theme/logi_theme.dart';

class CableEntry {
  const CableEntry({
    required this.hour,
    required this.icon,
    required this.tone,
    required this.child,
  });

  final String hour;
  final IconData icon;
  final StatusTone tone;
  final Widget child;
}

/// Saat xətti: bütün gün boyu gedən kabel, hər tapşırıq ona düyünlə qoşulur.
class CableTimeline extends StatelessWidget {
  const CableTimeline({required this.entries, super.key});

  final List<CableEntry> entries;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, entry) in entries.indexed)
        _Row(entry, first: i == 0, last: i == entries.length - 1),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.entry, {required this.first, required this.last});

  static const double _hourWidth = 54;
  static const double _node = 36;
  static const double _nodeTop = 18;
  static const double _cardLeft = _hourWidth + _node + 14;

  final CableEntry entry;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: CustomPaint(
          painter: _CablePainter(
            color: context.logi.cable,
            x: _hourWidth + _node / 2,
            nodeY: _nodeTop + _node / 2,
            cardX: _cardLeft + 8,
            first: first,
            last: last,
          ),
        ),
      ),
      Positioned(
        top: _nodeTop + 7,
        left: 0,
        width: _hourWidth,
        child: Text(entry.hour, style: context.text.titleMedium),
      ),
      Positioned(
        top: _nodeTop,
        left: _hourWidth,
        width: _node,
        height: _node,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: entry.tone.onContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(entry.icon, size: 20, color: entry.tone.container),
        ),
      ),
      Padding(
        padding: EdgeInsets.only(
          left: _cardLeft,
          bottom: last ? 0 : LogiSize.gap,
        ),
        child: entry.child,
      ),
    ],
  );
}

class _CablePainter extends CustomPainter {
  const _CablePainter({
    required this.color,
    required this.x,
    required this.nodeY,
    required this.cardX,
    required this.first,
    required this.last,
  });

  final Color color;
  final double x;
  final double nodeY;
  final double cardX;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5;
    canvas
      ..drawLine(
        Offset(x, first ? nodeY : 0),
        Offset(x, last ? nodeY : size.height),
        paint,
      )
      ..drawLine(Offset(x, nodeY), Offset(cardX, nodeY), paint);
  }

  @override
  bool shouldRepaint(_CablePainter old) =>
      color != old.color || first != old.first || last != old.last;
}
