import 'dart:math' as math;

import 'package:area_ticket/core/theme/app_colors.dart';
import 'package:area_ticket/features/tasks/domain/task_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  const c = AppColors.night;
  for (final s in TaskStatus.values) {
    test('status ${s.name} ən azı 7:1', () {
      final tone = c.tone(s);
      expect(
        _contrast(tone.container, tone.onContainer),
        greaterThanOrEqualTo(7),
      );
    });
  }
  test('mətn hər fonda ən azı 7:1', () {
    for (final bg in [c.canvas, c.surface, c.surfaceHigh]) {
      expect(_contrast(c.ink, bg), greaterThanOrEqualTo(7));
      expect(_contrast(c.inkMuted, bg), greaterThanOrEqualTo(7));
      expect(_contrast(c.danger, bg), greaterThanOrEqualTo(7));
    }
  });
  test('limon düymə 7:1, sahə çərçivəsi 3:1', () {
    expect(_contrast(c.accent, c.onAccent), greaterThanOrEqualTo(7));
    expect(_contrast(c.outline, c.surfaceHigh), greaterThanOrEqualTo(3));
  });
}
