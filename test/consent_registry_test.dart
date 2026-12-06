import 'package:flutter_test/flutter_test.dart';
import 'package:sofrigox_flutter_core_kit/sofrigox_flutter_core_kit.dart';

class _MemConsentRepo implements ConsentRepository {
  ConsentState stored = ConsentState.disabled();

  @override
  Future<ConsentState> load() async => stored;

  @override
  Future<void> save(ConsentState state) async => stored = state;
}

class _MemLegalRepo implements LegalRepository {
  final Map<String, String> versions = {};

  @override
  Future<void> accept(String docId, String version) async {
    versions[docId] = version;
  }

  @override
  Future<String?> acceptedVersion(String docId) async => versions[docId];

  @override
  Future<bool> needsConsent(String docId, String currentVersion) async =>
      versions[docId] != currentVersion;
}

class _FakeProvider implements ServiceProvider {
  _FakeProvider(this.id, this.requires);

  @override
  final String id;
  @override
  final Set<ConsentPurpose> requires;

  int enableCount = 0;
  int disableCount = 0;
  bool enabled = false;

  @override
  Future<void> enable() async {
    enableCount++;
    enabled = true;
  }

  @override
  Future<void> disable() async {
    disableCount++;
    enabled = false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ConsentCoordinator + ProviderRegistry', () {
    late ConsentCoordinator coordinator;
    late ProviderRegistry registry;
    late _FakeProvider analytics;
    late _FakeProvider ads;

    setUp(() async {
      coordinator = ConsentCoordinator(_MemConsentRepo());
      await coordinator.load();
      registry = ProviderRegistry();
      analytics = _FakeProvider('analytics', {ConsentPurpose.analytics});
      ads = _FakeProvider('ads', {ConsentPurpose.adsBasic});
      registry.registerAll([analytics, ads]);
      await registry.bind(coordinator.stream, coordinator.state);
    });

    tearDown(() async {
      await registry.dispose();
      await coordinator.dispose();
    });

    test('providers stay off until purposes granted', () {
      expect(analytics.enabled, isFalse);
      expect(ads.enabled, isFalse);
    });

    test('analytics enable/disable follows privacy choices', () async {
      await coordinator.applyPrivacyChoices(
        analyticsGranted: true,
        crashDiagnosticsGranted: false,
      );
      await pumpEventQueue();
      expect(analytics.enabled, isTrue);
      expect(ads.enabled, isFalse);

      await coordinator.applyPrivacyChoices(
        analyticsGranted: false,
        crashDiagnosticsGranted: false,
      );
      await pumpEventQueue();
      expect(analytics.enabled, isFalse);
      expect(analytics.disableCount, greaterThan(0));
    });

    test('ads enable when UMP allows canRequestAds', () async {
      await coordinator.applyUmpResult(
        canRequestAds: true,
        flowCompleted: true,
        adsPersonalized: true,
      );
      await pumpEventQueue();
      expect(ads.enabled, isTrue);
      expect(analytics.enabled, isFalse);
    });

    test('denying ads disables ads provider', () async {
      await coordinator.applyUmpResult(
        canRequestAds: true,
        flowCompleted: true,
      );
      await pumpEventQueue();
      expect(ads.enabled, isTrue);

      await coordinator.applyUmpResult(
        canRequestAds: false,
        flowCompleted: true,
      );
      await pumpEventQueue();
      expect(ads.enabled, isFalse);
    });
  });

  group('PrefsLegalRepository contract via memory', () {
    test('needsConsent uses != comparison', () async {
      final legal = _MemLegalRepo();
      expect(await legal.needsConsent('terms', '2026-12-01'), isTrue);
      await legal.accept('terms', '2026-12-01');
      expect(await legal.needsConsent('terms', '2026-12-01'), isFalse);
      expect(await legal.needsConsent('terms', '2026-09-01'), isTrue);
    });
  });

  group('ConsentState.requiresMet', () {
    test('empty requires is always met', () {
      final state = ConsentState.disabled();
      expect(state.requiresMet({}), isTrue);
    });

    test('all required must be granted', () {
      var state = ConsentState.disabled().withPurpose(
        ConsentPurpose.analytics,
        ConsentStatus.granted,
      );
      expect(state.requiresMet({ConsentPurpose.analytics}), isTrue);
      expect(
        state.requiresMet(
          {ConsentPurpose.analytics, ConsentPurpose.crashReporting},
        ),
        isFalse,
      );
    });
  });
}
