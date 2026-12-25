import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Yüklənən şəkildə loqonun özü haradadır və fonu nədir.
@immutable
class LogoScan {
  const LogoScan({
    required this.content,
    this.ground,
    this.light = false,
    this.photo = false,
  });

  /// RGBA piksellərdən: künclər eyni rəngdədirsə, o rəng fondur və kənar
  /// boşluq sayılmır. Fotoda künclər fərqlidir, onda şəkil bütöv götürülür.
  factory LogoScan.of(ByteData rgba, int width, int height) {
    final px = rgba.buffer.asUint8List(rgba.offsetInBytes, rgba.lengthInBytes);
    int at(int x, int y) => (y * width + x) * 4;
    final corners = [
      at(0, 0),
      at(width - 1, 0),
      at(0, height - 1),
      at(width - 1, height - 1),
    ];
    final clear = corners.every((i) => px[i + 3] < _faint);
    bool same(int i, int j) {
      for (var n = 0; n < 4; n++) {
        if ((px[i + n] - px[j + n]).abs() > _close) return false;
      }
      return true;
    }

    final flat =
        !clear &&
        corners.every((i) => px[i + 3] > 255 - _faint && same(i, corners[0]));
    var left = width, top = height, right = -1, bottom = -1;
    var brightness = 0.0, seen = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = at(x, y);
        if (px[i + 3] < _faint || (flat && same(i, corners[0]))) continue;
        left = math.min(left, x);
        right = math.max(right, x);
        top = math.min(top, y);
        bottom = math.max(bottom, y);
        brightness += (px[i] * 3 + px[i + 1] * 6 + px[i + 2]) / 2550;
        seen++;
      }
    }
    final c = corners[0];
    return LogoScan(
      // Tam boş şəkildə bütün sahə qalır.
      content: seen == 0
          ? Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble())
          : Rect.fromLTRB(
              left.toDouble(),
              top.toDouble(),
              right + 1,
              bottom + 1,
            ),
      ground: flat ? Color.fromARGB(255, px[c], px[c + 1], px[c + 2]) : null,
      light: seen > 0 && brightness / seen > .7,
      photo: !clear && !flat,
    );
  }

  static const _faint = 16;
  static const _close = 24;

  /// Loqonun boşluqsuz sahəsi, şəklin pikselləri ilə.
  final Rect content;

  /// Şəklin öz fonu. Şəffaf şəkildə və fotoda yoxdur.
  final Color? ground;

  /// Loqo açıq rənglidir, ağ fonda görünməz.
  final bool light;

  /// Kənarı fon deyil: şəkil çərçivəni doldurmalıdır.
  final bool photo;
}

/// Loqonun kvadrat çərçivədə yeri. Çərçivənin tərəfi 1-dir.
@immutable
class LogoPlacement {
  const LogoPlacement(this.scan, {this.zoom = 1, this.shift = Offset.zero});

  /// Loqo bütöv sığır, foto isə çərçivəni doldurur.
  factory LogoPlacement.start(LogoScan scan) => LogoPlacement(
    scan,
    zoom: scan.photo
        ? (scan.content.longestSide / scan.content.shortestSide / _fill).clamp(
            minZoom,
            maxZoom,
          )
        : 1,
  );

  static const minZoom = .5;
  static const maxZoom = 5.0;

  /// Böyüdülməmiş loqo çərçivənin bu hissəsini tutur.
  static const _fill = .84;

  final LogoScan scan;
  final double zoom;
  final Offset shift;

  /// Şəklin bir pikselinin çərçivədəki ölçüsü.
  double get _scale => _fill * zoom / scan.content.longestSide;

  LogoPlacement moved(Offset by) => _at(zoom, shift + by);

  LogoPlacement zoomed(double value) {
    final next = value.clamp(minZoom, maxZoom);
    // Çərçivənin ortasındakı nöqtə yerində qalır.
    return _at(next, shift * (next / zoom));
  }

  /// Loqonun heç olmasa yarısı və ya bir kənarı çərçivədə qalır.
  LogoPlacement _at(double zoom, Offset shift) {
    final size = scan.content.size * (_fill * zoom / scan.content.longestSide);
    final x = math.max(.5, size.width / 2), y = math.max(.5, size.height / 2);
    return LogoPlacement(
      scan,
      zoom: zoom,
      shift: Offset(shift.dx.clamp(-x, x), shift.dy.clamp(-y, y)),
    );
  }

  /// Bütün şəklin çərçivədəki yeri.
  Rect place(Size image) {
    final center = const Offset(.5, .5) + shift;
    return (center - scan.content.center * _scale) & (image * _scale);
  }
}
