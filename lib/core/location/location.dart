import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_location_android.dart'
    if (dart.library.js_interop) 'device_location_web.dart';

/// Xəritədə bir nöqtə. Yalnız işçi özü basanda, bir dəfə götürülür.
@immutable
class SitePoint {
  const SitePoint({
    required this.lat,
    required this.lng,
    required this.accuracy,
  });

  static SitePoint? fromMap(Object? data) => switch (data) {
    {
      'lat': final num lat,
      'lng': final num lng,
      'accuracy': final num accuracy,
    } =>
      SitePoint(
        lat: lat.toDouble(),
        lng: lng.toDouble(),
        accuracy: accuracy.toDouble(),
      ),
    _ => null,
  };

  final double lat;
  final double lng;

  /// Xəta payı, metr.
  final double accuracy;

  Uri get mapUri => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$lat,$lng',
  });

  Map<String, Object?> toJson() => {
    'lat': lat,
    'lng': lng,
    'accuracy': accuracy,
  };
}

abstract interface class LocationSource {
  /// Lazım olsa icazə istəyir. Alınmasa `AppFailure.locationDenied` və ya
  /// `AppFailure.locationOff` atır.
  Future<SitePoint> current();
}

final locationSourceProvider = Provider<LocationSource>(
  (ref) => const DeviceLocation(),
);
