import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/logo_frame.dart';

/// Serverdəki həddin eynisi (`server/src/validate.js`).
const maxLogoBytes = 150 * 1024;

/// Loqonu kvadrat çərçivədə yerləşdirir. PNG qaytarır, imtinada `null`.
/// Şəkil açılmasa, `AppFailure.badPhoto` atır.
Future<Uint8List?> showLogoEditor(
  BuildContext context, {
  required Uint8List source,
  required String companyName,
}) async {
  final ui.Image image;
  final LogoScan scan;
  try {
    final codec = await ui.instantiateImageCodec(source);
    image = (await codec.getNextFrame()).image;
    codec.dispose();
    final pixels = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    scan = LogoScan.of(pixels!, image.width, image.height);
  } on Object {
    throw AppFailure.badPhoto;
  }
  try {
    if (!context.mounted) return null;
    return await showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LogoEditor(image, scan, companyName),
    );
  } finally {
    // Pəncərənin bağlanma animasiyası şəkli hələ çəkir.
    Future<void>.delayed(const Duration(seconds: 1), image.dispose);
  }
}

void _paintLogo(
  Canvas canvas,
  double side,
  ui.Image image,
  LogoPlacement placement,
  Color ground,
) {
  final size = Size(image.width.toDouble(), image.height.toDouble());
  final frame = Offset.zero & Size.square(side);
  final to = placement.place(size);
  canvas
    ..save()
    ..clipRect(frame)
    ..drawRect(frame, Paint()..color = ground)
    ..drawImageRect(
      image,
      Offset.zero & size,
      Rect.fromLTWH(
        to.left * side,
        to.top * side,
        to.width * side,
        to.height * side,
      ),
      Paint()..filterQuality = FilterQuality.medium,
    )
    ..restore();
}

class _LogoEditor extends StatefulWidget {
  const _LogoEditor(this.image, this.scan, this.companyName);

  final ui.Image image;
  final LogoScan scan;
  final String companyName;

  @override
  State<_LogoEditor> createState() => _LogoEditorState();
}

class _LogoEditorState extends State<_LogoEditor> {
  static const double _side = 232;

  late var _place = LogoPlacement.start(widget.scan);
  var _zoomAtStart = 1.0;
  Color? _ground;
  var _busy = false;

  Color get _chosen =>
      widget.scan.ground ??
      _ground ??
      (widget.scan.light ? context.colors.canvas : context.colors.ink);

  Future<void> _save() async {
    setState(() => _busy = true);
    final ground = _chosen;
    Uint8List? png;
    // Foto kimi loqonun PNG-si böyük çıxa bilər, onda ölçü azalır.
    for (final side in const [256, 192, 128]) {
      final recorder = ui.PictureRecorder();
      _paintLogo(
        Canvas(recorder),
        side.toDouble(),
        widget.image,
        _place,
        ground,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(side, side);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      picture.dispose();
      image.dispose();
      png = data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      if (png != null && png.length <= maxLogoBytes) break;
    }
    if (mounted) Navigator.of(context).pop(png);
  }

  Widget _logo(double side, double radius) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      size: Size.square(side),
      painter: _LogoPainter(widget.image, _place, _chosen),
    ),
  );

  Widget _frame(AppLocalizations l) {
    final media = MediaQuery.of(context);
    return Semantics(
      label: l.logoFrame,
      image: true,
      child: Listener(
        onPointerSignal: (event) {
          if (event is! PointerScrollEvent) return;
          GestureBinding.instance.pointerSignalResolver.register(
            event,
            (_) => setState(
              () => _place = _place.zoomed(
                _place.zoom * (event.scrollDelta.dy < 0 ? 1.1 : 1 / 1.1),
              ),
            ),
          );
        },
        // Loqo sürüşəndə pəncərə sürüşməsin deyə, burada hərəkət tez tutulur.
        child: MediaQuery(
          data: media.copyWith(
            gestureSettings: const DeviceGestureSettings(touchSlop: 4),
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (_) => _zoomAtStart = _place.zoom,
            onScaleUpdate: (d) => setState(
              () => _place = _place
                  .zoomed(_zoomAtStart * d.scale)
                  .moved(d.focalPointDelta / _side),
            ),
            child: MouseRegion(
              cursor: SystemMouseCursors.move,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_side / 4),
                  border: Border.all(color: context.colors.outline),
                ),
                child: _logo(_side, _side / 4),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(AppSize.gutter),
      title: Text(l.logoEditTitle),
      content: SizedBox(
        width: 360,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              l.logoEditHelp,
              style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
            ),
            Center(child: _frame(l)),
            Row(
              children: [
                Icon(Icons.zoom_out, color: c.inkMuted),
                Expanded(
                  child: Semantics(
                    label: l.logoZoom,
                    child: Slider(
                      min: LogoPlacement.minZoom,
                      max: LogoPlacement.maxZoom,
                      value: _place.zoom,
                      onChanged: (v) =>
                          setState(() => _place = _place.zoomed(v)),
                    ),
                  ),
                ),
                Icon(Icons.zoom_in, color: c.inkMuted),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l.logoCenter,
                  icon: const Icon(Icons.center_focus_strong_outlined),
                  onPressed: () =>
                      setState(() => _place = LogoPlacement.start(widget.scan)),
                ),
              ],
            ),
            // Şəklin öz fonu varsa, başqa rəng onun ətrafında yamaq olardı.
            if (widget.scan.ground == null) ...[
              Text(l.logoGround, style: context.text.titleMedium),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (color, label) in [
                    (c.ink, l.logoGroundLight),
                    (c.canvas, l.logoGroundDark),
                  ])
                    ChoiceChip(
                      showCheckmark: false,
                      avatar: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.outline),
                        ),
                        child: const SizedBox.square(dimension: 20),
                      ),
                      label: Text(label),
                      selected: _chosen == color,
                      onSelected: (_) => setState(() => _ground = color),
                    ),
                ],
              ),
            ],
            Text(l.logoPreview, style: context.text.titleMedium),
            // Tətbiqin yuxarısındakı sətrin eynisi (`AppShell`).
            Row(
              spacing: 12,
              children: [
                _logo(44, 11),
                Expanded(
                  child: Text(
                    widget.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.image, this.placement, this.ground);

  final ui.Image image;
  final LogoPlacement placement;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintLogo(canvas, size.width, image, placement, ground);

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.placement != placement || old.ground != ground || old.image != image;
}
