import 'dart:typed_data';

import 'package:area_ticket/features/company/domain/logo_frame.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// `size` x `size` fon, içində `mark` sahəsi başqa rəngdədir.
ByteData _image(int size, Color ground, Rect mark, Color ink) {
  final px = Uint8List(size * size * 4);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final c = mark.contains(Offset(x + .5, y + .5)) ? ink : ground;
      px.setAll((y * size + x) * 4, [
        (c.r * 255).round(),
        (c.g * 255).round(),
        (c.b * 255).round(),
        (c.a * 255).round(),
      ]);
    }
  }
  return px.buffer.asByteData();
}

void main() {
  const mark = Rect.fromLTWH(10, 40, 60, 20);

  test('kənar boşluq sayılmır, fonun rəngi tapılır', () {
    const blue = Color(0xFF102040);
    final flat = LogoScan.of(_image(100, blue, mark, Colors.white), 100, 100);
    expect(flat.content, mark);
    expect(flat.ground, blue);
    expect(flat.light, isTrue);

    final clear = LogoScan.of(
      _image(100, Colors.transparent, mark, Colors.black),
      100,
      100,
    );
    expect(clear.content, mark);
    expect(clear.ground, isNull);
    expect(clear.light, isFalse);
  });

  test('foto və tam boş şəkil bütöv götürülür', () {
    const all = Rect.fromLTWH(0, 0, 100, 100);
    final photo = LogoScan.of(
      _image(100, Colors.red, const Rect.fromLTWH(0, 0, 50, 100), Colors.blue),
      100,
      100,
    );
    expect((photo.content, photo.ground, photo.photo), (all, null, true));
    final blank = LogoScan.of(
      _image(100, Colors.white, Rect.zero, Colors.white),
      100,
      100,
    );
    expect(blank.content, all);
  });

  test('loqo ortada başlayır, çərçivədən çıxmır', () {
    const size = Size(100, 100);
    Offset middle(LogoPlacement p) {
      final to = p.place(size);
      return to.topLeft + mark.center * (to.width / size.width);
    }

    final start = LogoPlacement.start(const LogoScan(content: mark));
    expect(middle(start), offsetMoreOrLessEquals(const Offset(.5, .5)));
    expect(start.place(size).width, closeTo(1.4, .001));

    final moved = start.moved(const Offset(.1, -.1));
    expect(middle(moved), offsetMoreOrLessEquals(const Offset(.6, .4)));
    expect(start.moved(const Offset(9, 9)).shift, const Offset(.5, .5));
    expect(start.zoomed(99).zoom, LogoPlacement.maxZoom);
    expect(start.zoomed(0).zoom, LogoPlacement.minZoom);
    // Enli loqo böyüdüləndə də yuxarı-aşağı itmir.
    final far = start.zoomed(5).moved(const Offset(9, 9)).shift;
    expect(far.dx, closeTo(2.1, .001));
    expect(far.dy, closeTo(.7, .001));
  });

  test('foto çərçivəni doldurur', () {
    const wide = LogoScan(content: Rect.fromLTWH(0, 0, 160, 90), photo: true);
    final to = LogoPlacement.start(wide).place(const Size(160, 90));
    expect(to.top, closeTo(0, .001));
    expect(to.height, closeTo(1, .001));
  });
}
