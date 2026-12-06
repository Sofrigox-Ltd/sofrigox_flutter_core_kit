import 'dart:async';

import 'consent_purpose.dart';
import 'consent_repository.dart';
import 'consent_state.dart';

/// Owns the live [ConsentState] stream and persists changes.
class ConsentCoordinator {
  ConsentCoordinator(this._repository);

  final ConsentRepository _repository;
  final _controller = StreamController<ConsentState>.broadcast();
  ConsentState _state = ConsentState.disabled();
  bool _loaded = false;

  ConsentState get state => _state;
  Stream<ConsentState> get stream => _controller.stream;
  bool get isLoaded => _loaded;

  Future<ConsentState> load() async {
    _state = await _repository.load();
    _loaded = true;
    _controller.add(_state);
    return _state;
  }

  Future<void> applyPrivacyChoices({
    required bool analyticsGranted,
    required bool crashDiagnosticsGranted,
  }) async {
    var next = _state.copyWith(privacyChoicesAnswered: true);
    next = next.withPurpose(
      ConsentPurpose.analytics,
      analyticsGranted ? ConsentStatus.granted : ConsentStatus.denied,
    );
    next = next.withPurpose(
      ConsentPurpose.crashReporting,
      crashDiagnosticsGranted ? ConsentStatus.granted : ConsentStatus.denied,
    );
    await _commit(next);
  }

  Future<void> applyUmpResult({
    required bool canRequestAds,
    required bool flowCompleted,
    bool? adsPersonalized,
  }) async {
    var next = _state.copyWith(
      canRequestAds: canRequestAds,
      umpFlowCompleted: flowCompleted,
    );
    next = next.withPurpose(
      ConsentPurpose.adsBasic,
      canRequestAds ? ConsentStatus.granted : ConsentStatus.denied,
    );
    if (adsPersonalized != null) {
      next = next.withPurpose(
        ConsentPurpose.adsPersonalized,
        adsPersonalized ? ConsentStatus.granted : ConsentStatus.denied,
      );
    }
    await _commit(next);
  }

  Future<void> applyTracking(bool granted) async {
    await _commit(
      _state.withPurpose(
        ConsentPurpose.tracking,
        granted ? ConsentStatus.granted : ConsentStatus.denied,
      ),
    );
  }

  Future<void> _commit(ConsentState next) async {
    if (next == _state) return;
    _state = next;
    await _repository.save(next);
    _controller.add(next);
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
