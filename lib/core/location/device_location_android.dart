import 'package:flutter/services.dart';

import '../errors/app_failure.dart';
import 'location.dart';

/// Android tərəfi: `MainActivity.kt`.
class DeviceLocation implements LocationSource {
  const DeviceLocation();

  static const _channel = MethodChannel('az.areaticket.app/location');

  @override
  Future<SitePoint> current() async {
    try {
      final point = SitePoint.fromMap(
        await _channel.invokeMapMethod<String, Object?>('current'),
      );
      return point ?? (throw AppFailure.locationOff);
    } on PlatformException catch (e) {
      throw e.code == 'denied'
          ? AppFailure.locationDenied
          : AppFailure.locationOff;
    } on MissingPluginException {
      throw AppFailure.locationOff;
    }
  }
}
