import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/location/location.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/photos.dart';
import '../../../core/widgets/submit.dart';
import '../../../l10n/app_localizations.dart';

/// "Başladım": işçi əraziyə çatdığını şəkil və ya yeri ilə göstərir.
Future<void> showArrivalSheet(
  BuildContext context, {
  required Future<void> Function(List<Uint8List> photos, SitePoint? location)
  onSubmit,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ArrivalSheet(onSubmit),
);

class _ArrivalSheet extends ConsumerStatefulWidget {
  const _ArrivalSheet(this.onSubmit);

  final Future<void> Function(List<Uint8List>, SitePoint?) onSubmit;

  @override
  ConsumerState<_ArrivalSheet> createState() => _ArrivalSheetState();
}

class _ArrivalSheetState extends ConsumerState<_ArrivalSheet> with Submitting {
  var _photos = <Uint8List>[];
  SitePoint? _location;
  var _locating = false;
  AppFailure? _locationFailure;
  var _missing = false;

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationFailure = null;
    });
    SitePoint? found;
    AppFailure? failed;
    try {
      found = await ref.read(locationSourceProvider).current();
    } on AppFailure catch (e) {
      failed = e;
    } on Exception {
      failed = AppFailure.locationOff;
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _location = found;
      _locationFailure = failed;
      if (found != null) _missing = false;
    });
  }

  Future<void> _send() async {
    if (_photos.isEmpty && _location == null) {
      setState(() => _missing = true);
      return;
    }
    final sent = await submit(() => widget.onSubmit(_photos, _location));
    if (sent && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(l.arrivalTitle, style: context.text.headlineMedium),
          Text(l.arrivalHelp, style: context.text.bodyLarge),
          PhotoField(
            photos: _photos,
            onChanged: (p) => setState(() {
              _photos = p;
              if (p.isNotEmpty) _missing = false;
            }),
          ),
          if (_location case final location?)
            Row(
              spacing: 10,
              children: [
                Icon(Icons.check_circle_outline, color: c.accent),
                Expanded(
                  child: Text(
                    l.arrivalLocated(location.accuracy.round()),
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            )
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, AppSize.touch),
                textStyle: context.text.labelMedium,
              ),
              icon: _locating
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.my_location, size: 22),
              label: Text(_locating ? l.arrivalLocating : l.arrivalLocate),
              onPressed: _locating || busy ? null : _locate,
            ),
          if (_locationFailure case final failure?)
            ErrorNotice(failure.message(l)),
          if (_missing) ErrorNotice(l.arrivalRequired),
          if (failure case final failure?) ErrorNotice(failure.message(l)),
          BusyButton(label: l.actionStart, busy: busy, onPressed: _send),
        ],
      ),
    );
  }
}
