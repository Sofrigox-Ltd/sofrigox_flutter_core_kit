import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' as gma;

/// Kit-level UMP status (mirrors google_mobile_ads ConsentStatus).
enum UmpConsentStatus {
  unknown,
  notRequired,
  required,
  obtained,
}

/// Result of a UMP gatherConsent pass.
class UmpGatherResult {
  const UmpGatherResult({
    required this.ready,
    required this.canRequestAds,
    required this.status,
    this.errorMessage,
  });

  /// True when status is obtained or notRequired.
  final bool ready;
  final bool canRequestAds;
  final UmpConsentStatus status;
  final String? errorMessage;

  bool get failed => errorMessage != null && !ready;
}

UmpConsentStatus _mapStatus(gma.ConsentStatus status) => switch (status) {
      gma.ConsentStatus.notRequired => UmpConsentStatus.notRequired,
      gma.ConsentStatus.required => UmpConsentStatus.required,
      gma.ConsentStatus.obtained => UmpConsentStatus.obtained,
      gma.ConsentStatus.unknown => UmpConsentStatus.unknown,
    };

/// Google UMP wrapper. Separate from Firebase analytics/crash consent.
class UmpGateway {
  UmpGateway({
    bool Function()? isSupportedPlatform,
    this.debugSettings,
  }) : _isSupported = isSupportedPlatform ?? _defaultSupported;

  final bool Function() _isSupported;
  final gma.ConsentDebugSettings? debugSettings;

  static bool _defaultSupported() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<UmpGatherResult> gatherConsent() async {
    if (!_isSupported()) {
      return const UmpGatherResult(
        ready: true,
        canRequestAds: false,
        status: UmpConsentStatus.notRequired,
      );
    }

    try {
      final updateError = await _requestConsentInfoUpdate();
      if (updateError != null) {
        debugPrint(
          'UMP requestConsentInfoUpdate failed: '
          '${updateError.errorCode} ${updateError.message}',
        );
        return await _snapshot(error: updateError);
      }

      gma.FormError? formError;
      await gma.ConsentForm.loadAndShowConsentFormIfRequired((error) {
        formError = error;
      });
      if (formError != null) {
        debugPrint(
          'UMP loadAndShowConsentFormIfRequired: '
          '${formError!.errorCode} ${formError!.message}',
        );
      }
      return await _snapshot(error: formError);
    } catch (e, st) {
      debugPrint('UMP gatherConsent threw: $e');
      debugPrintStack(stackTrace: st);
      return const UmpGatherResult(
        ready: false,
        canRequestAds: false,
        status: UmpConsentStatus.unknown,
      );
    }
  }

  Future<bool> isPrivacyOptionsRequired() async {
    if (!_isSupported()) return false;
    final status = await gma.ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();
    return status == gma.PrivacyOptionsRequirementStatus.required;
  }

  Future<String?> showPrivacyOptionsForm() async {
    if (!_isSupported()) return null;
    gma.FormError? error;
    await gma.ConsentForm.showPrivacyOptionsForm((e) {
      error = e;
    });
    if (error == null) return null;
    return '${error!.errorCode} ${error!.message}';
  }

  Future<bool> canRequestAds() async {
    if (!_isSupported()) return false;
    return gma.ConsentInformation.instance.canRequestAds();
  }

  Future<UmpGatherResult> _snapshot({gma.FormError? error}) async {
    final status = await gma.ConsentInformation.instance.getConsentStatus();
    final canRequest = await gma.ConsentInformation.instance.canRequestAds();
    final ready = status == gma.ConsentStatus.obtained ||
        status == gma.ConsentStatus.notRequired;
    return UmpGatherResult(
      ready: ready,
      canRequestAds: canRequest,
      status: _mapStatus(status),
      errorMessage: error == null ? null : '${error.errorCode} ${error.message}',
    );
  }

  Future<gma.FormError?> _requestConsentInfoUpdate() {
    final completer = Completer<gma.FormError?>();
    gma.ConsentInformation.instance.requestConsentInfoUpdate(
      gma.ConsentRequestParameters(consentDebugSettings: debugSettings),
      () {
        if (!completer.isCompleted) completer.complete(null);
      },
      (gma.FormError error) {
        if (!completer.isCompleted) completer.complete(error);
      },
    );
    return completer.future;
  }
}
