import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../errors/app_failure.dart';
import '../theme/app_theme.dart';

/// Serverdəki həddin eynisi (`server/src/validate.js`).
const maxPhotoBytes = 700 * 1024;

abstract interface class PhotoPicker {
  /// Seçilməsə boş siyahı. Şəkil göndərilməzdən əvvəl kiçildilir.
  Future<List<Uint8List>> pick({required bool camera, required int limit});

  /// Şirkət loqosu, yerləşdirmək üçün. Şəffaf fon saxlanır.
  Future<Uint8List?> pickLogo();
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => DevicePhotoPicker(ImagePicker()),
);

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker(this._picker);

  final ImagePicker _picker;

  @override
  Future<List<Uint8List>> pick({
    required bool camera,
    required int limit,
  }) async {
    const side = 1280.0, quality = 65;
    final files = camera || limit == 1
        ? [
            ?await _picker.pickImage(
              source: camera ? ImageSource.camera : ImageSource.gallery,
              maxWidth: side,
              maxHeight: side,
              imageQuality: quality,
            ),
          ]
        : await _picker.pickMultiImage(
            maxWidth: side,
            maxHeight: side,
            imageQuality: quality,
            limit: limit,
          );
    final photos = <Uint8List>[];
    for (final file in files.take(limit)) {
      final bytes = await file.readAsBytes();
      if (bytes.length > maxPhotoBytes) throw AppFailure.badPhoto;
      photos.add(bytes);
    }
    return photos;
  }

  @override
  Future<Uint8List?> pickLogo() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    return file?.readAsBytes();
  }
}

/// Seçilmiş şəkillər və "Kamera" / "Qalereya" düymələri.
class PhotoField extends ConsumerStatefulWidget {
  const PhotoField({
    required this.photos,
    required this.onChanged,
    this.max = 4,
    super.key,
  });

  final List<Uint8List> photos;
  final ValueChanged<List<Uint8List>> onChanged;
  final int max;

  @override
  ConsumerState<PhotoField> createState() => _PhotoFieldState();
}

class _PhotoFieldState extends ConsumerState<PhotoField> {
  AppFailure? _failure;

  Future<void> _pick(bool camera) async {
    AppFailure? failure;
    try {
      final added = await ref
          .read(photoPickerProvider)
          .pick(camera: camera, limit: widget.max - widget.photos.length);
      if (added.isNotEmpty) widget.onChanged([...widget.photos, ...added]);
    } on AppFailure catch (e) {
      failure = e;
    } on Exception {
      // Kamera və ya şəkil icazəsi verilməyib.
      failure = AppFailure.badPhoto;
    }
    if (mounted) setState(() => _failure = failure);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final full = widget.photos.length >= widget.max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (widget.photos.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, photo) in widget.photos.indexed)
                Stack(
                  children: [
                    PhotoThumb(photo),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        tooltip: l.photoRemove,
                        icon: const Icon(Icons.close, size: 20),
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(48),
                          backgroundColor: context.colors.sheet,
                        ),
                        onPressed: () =>
                            widget.onChanged([...widget.photos]..removeAt(i)),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        if (!full)
          Row(
            spacing: 12,
            children: [
              for (final (camera, icon, label) in [
                (true, Icons.photo_camera_outlined, l.photoCamera),
                (false, Icons.photo_library_outlined, l.photoGallery),
              ])
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, AppSize.touch),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: context.text.labelMedium,
                    ),
                    icon: Icon(icon, size: 22),
                    label: Text(label),
                    onPressed: () => _pick(camera),
                  ),
                ),
            ],
          ),
        if (_failure case final failure?)
          Text(
            failure.message(l),
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.danger,
            ),
          ),
      ],
    );
  }
}

/// Kiçik şəkil. Basanda tam ekranda açılır.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb(this.bytes, {super.key, this.size = 104});

  final Uint8List bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.photoOpen,
      child: Material(
        color: context.colors.surfaceHigh,
        borderRadius: BorderRadius.circular(AppSize.fieldRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => _FullPhoto(bytes),
          ),
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => SizedBox.square(
              dimension: size,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
    );
  }
}

class _FullPhoto extends StatelessWidget {
  const _FullPhoto(this.bytes);

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: context.colors.canvas,
    child: SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 5,
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          ),
          Positioned(
            top: 12,
            right: 16,
            child: IconButton(
              tooltip: AppLocalizations.of(context).close,
              style: IconButton.styleFrom(
                backgroundColor: context.colors.sheet,
              ),
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    ),
  );
}
