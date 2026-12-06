import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics_service.dart';

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;
  bool _enabled = false;

  @override
  bool get isEnabled => _enabled;

  void setEnabled(bool value) => _enabled = value;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    if (!_enabled) return;
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (e, st) {
      debugPrint('Analytics logEvent skipped: $e');
      debugPrintStack(stackTrace: st);
    }
  }

  @override
  Future<void> setUserId(String? userId) async {
    if (!_enabled) return;
    try {
      await _analytics.setUserId(id: userId);
    } catch (e, st) {
      debugPrint('Analytics setUserId skipped: $e');
      debugPrintStack(stackTrace: st);
    }
  }
}
