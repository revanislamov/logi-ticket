import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Bilet kartı: yanlarında kəsik, kəsiklərin arasında qırıq xətt.
/// Yuxarıda işin özü, aşağıda onun vəziyyəti.
class TicketCard extends StatelessWidget {
  const TicketCard({
    required this.body,
    required this.stub,
    this.onTap,
    super.key,
  });

  static const double stubHeight = 60;

  final Widget body;

  /// Biletin alt hissəsi. Hündürlüyü sabitdir ki, kəsik xəttin üstünə düşsün.
  final Widget stub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Böyük şriftdə alt hissə də böyüyür.
    final height = math.max(
      stubHeight,
      MediaQuery.textScalerOf(context).scale(stubHeight * .75),
    );
    return Material(
      color: context.colors.surface,
      shape: _TicketBorder(notchFromBottom: height, edge: context.colors.edge),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: body,
            ),
            CustomPaint(painter: _Perforation(context.colors.divider)),
            SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: stub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const double _notch = 9;

class _TicketBorder extends ShapeBorder {
  const _TicketBorder({required this.notchFromBottom, required this.edge});

  final double notchFromBottom;
  final Color edge;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final y = rect.bottom - notchFromBottom;
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          rect,
          const Radius.circular(AppSize.cardRadius),
        ),
      ),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(rect.left, y), radius: _notch))
        ..addOval(
          Rect.fromCircle(center: Offset(rect.right, y), radius: _notch),
        ),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      canvas.drawPath(
        getOuterPath(rect),
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          // Yarısını kartın öz kəsimi gizlədir, 1 dp görünür.
          ..strokeWidth = 2,
      );

  @override
  ShapeBorder scale(double t) =>
      _TicketBorder(notchFromBottom: notchFromBottom * t, edge: edge);

  @override
  bool operator ==(Object other) =>
      other is _TicketBorder &&
      other.notchFromBottom == notchFromBottom &&
      other.edge == edge;

  @override
  int get hashCode => Object.hash(notchFromBottom, edge);
}

class _Perforation extends CustomPainter {
  const _Perforation(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x = _notch + 9; x < size.width - _notch - 9; x += 10) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_Perforation old) => old.color != color;
}
