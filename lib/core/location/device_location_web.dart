import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../errors/app_failure.dart';
import 'location.dart';

/// Brauzerin öz yer xidməti. Yalnız https və localhost-da işləyir.
class DeviceLocation implements LocationSource {
  const DeviceLocation();

  @override
  Future<SitePoint> current() {
    final result = Completer<SitePoint>();
    web.window.navigator.geolocation.getCurrentPosition(
      (web.GeolocationPosition position) {
        final at = position.coords;
        result.complete(
          SitePoint(lat: at.latitude, lng: at.longitude, accuracy: at.accuracy),
        );
      }.toJS,
      (web.GeolocationPositionError error) {
        result.completeError(
          error.code == web.GeolocationPositionError.PERMISSION_DENIED
              ? AppFailure.locationDenied
              : AppFailure.locationOff,
        );
      }.toJS,
      web.PositionOptions(
        enableHighAccuracy: true,
        timeout: 20000,
        maximumAge: 0,
      ),
    );
    return result.future;
  }
}
