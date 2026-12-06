import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// iOS App Tracking Transparency via [Permission.appTrackingTransparency].
class AttGateway {
  AttGateway({bool Function()? isIos})
      : isIos = isIos ?? _defaultIsIos;

  final bool Function() isIos;

  static bool _defaultIsIos() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Returns true when tracking is authorized (or platform is not iOS).
  Future<bool> requestTracking() async {
    if (!isIos()) return true;
    try {
      var status = await Permission.appTrackingTransparency.status;
      if (status.isDenied) {
        status = await Permission.appTrackingTransparency.request();
      }
      return status.isGranted || status.isLimited;
    } catch (e, st) {
      debugPrint('ATT request skipped: $e');
      debugPrintStack(stackTrace: st);
      return false;
    }
  }

  Future<bool> isAuthorized() async {
    if (!isIos()) return true;
    try {
      final status = await Permission.appTrackingTransparency.status;
      return status.isGranted || status.isLimited;
    } catch (_) {
      return false;
    }
  }
}
