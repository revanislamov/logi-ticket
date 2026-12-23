import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:logi_ticket/core/theme/logi_colors.dart';
import 'package:logi_ticket/features/tasks/domain/task_status.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  for (final (name, c) in [
    ('açıq', LogiColors.light),
    ('tünd', LogiColors.dark),
  ]) {
    group('$name tema kontrastı', () {
      for (final s in TaskStatus.values) {
        test('status ${s.name} ən azı 7:1', () {
          final tone = c.tone(s);
          expect(
            _contrast(tone.container, tone.onContainer),
            greaterThanOrEqualTo(7),
          );
        });
      }
      test('mətn ən azı 7:1', () {
        for (final bg in [c.canvas, c.surface]) {
          expect(_contrast(c.ink, bg), greaterThanOrEqualTo(7));
        }
        expect(_contrast(c.inkMuted, c.surface), greaterThanOrEqualTo(7));
        expect(_contrast(c.selected, c.onSelected), greaterThanOrEqualTo(7));
      });
      test('qırmızı düymə 4.5:1, sahə çərçivəsi 3:1', () {
        expect(_contrast(c.action, c.onAction), greaterThanOrEqualTo(4.5));
        expect(_contrast(c.outline, c.surface), greaterThanOrEqualTo(3));
      });
    });
  }
}
