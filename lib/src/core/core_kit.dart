import '../ads/ads_eligibility.dart';
import '../ads/ads_service.dart';
import '../ads/app_open_controller.dart';
import '../ads/fullscreen_ad_controller.dart';
import '../analytics/analytics_provider.dart';
import '../analytics/analytics_service.dart';
import '../analytics/firebase_analytics_service.dart';
import '../att/att_gateway.dart';
import '../consent/consent_coordinator.dart';
import '../consent/consent_purpose.dart';
import '../consent/consent_repository.dart';
import '../consent/consent_service.dart';
import '../consent/consent_state.dart';
import '../consent/firebase_consent_backend.dart';
import '../core/core_kit_config.dart';
import '../core/core_logger.dart';
import '../core/result.dart';
import '../legal/legal_repository.dart';
import '../legal/onboarding_repository.dart';
import '../permissions/permission_service.dart';
import '../providers/provider_registry.dart';
import '../ump/ump_gateway.dart';

/// Single entry point for consent-gated kit services.
abstract final class CoreKit {
  static bool _bootstrapped = false;
  static late CoreKitConfig _config;
  static late ConsentCoordinator _consent;
  static late ProviderRegistry _registry;
  static late ConsentService _consentService;
  static late LegalRepository _legal;
  static late OnboardingRepository _onboarding;
  static late PermissionService _permissions;
  static late UmpGateway _ump;
  static late AttGateway _att;
  static late AnalyticsService _analytics;
  static AdsService? _ads;
  static AppOpenController? _appOpen;
  static InterstitialController? _interstitial;
  static RewardedController? _rewarded;

  static bool get isBootstrapped => _bootstrapped;
  static CoreKitConfig get config => _config;
  static ConsentCoordinator get consent => _consent;
  static ConsentState get consentState => _consent.state;
  static Stream<ConsentState> get consentStream => _consent.stream;
  static LegalRepository get legal => _legal;
  static OnboardingRepository get onboarding => _onboarding;
  static PermissionService get permissions => _permissions;
  static UmpGateway get ump => _ump;
  static AttGateway get att => _att;
  static AnalyticsService get analytics => _analytics;
  static AdsService? get ads => _ads;
  static bool get canRequestAds => _ads?.canRequestAds ?? false;
  static AppOpenController? get appOpen => _appOpen;
  static InterstitialController? get interstitial => _interstitial;
  static RewardedController? get rewarded => _rewarded;
  static ProviderRegistry get registry => _registry;

  /// Idempotent bootstrap. Never throws — failures become [Err] / logs.
  static Future<Result<void>> bootstrap(CoreKitConfig config) async {
    if (_bootstrapped) return const Ok(null);

    try {
      _config = config;
      _legal = config.legalRepository ?? PrefsLegalRepository();
      _onboarding =
          config.onboardingRepository ?? PrefsOnboardingRepository();
      _permissions = const PermissionService();
      _ump = config.umpGateway ?? UmpGateway();
      _att = config.attGateway ?? AttGateway();

      final consentRepo =
          config.consentRepository ?? PrefsConsentRepository();
      _consent = ConsentCoordinator(consentRepo);
      await _consent.load();

      _consentService = ConsentService(
        backend: config.consentBackend ?? FirebaseConsentBackend(),
      );
      // Start collection off until registry enables providers.
      await _consentService.applyConsent(
        analyticsGranted: false,
        crashDiagnosticsGranted: false,
      );

      final firebaseAnalytics = FirebaseAnalyticsService();
      _analytics = firebaseAnalytics;

      _registry = ProviderRegistry();
      _registry.register(
        AnalyticsConsentProvider(
          consentService: _consentService,
          analytics: firebaseAnalytics,
          crashGranted: () =>
              _consent.state.isGranted(ConsentPurpose.crashReporting),
        ),
      );
      _registry.register(
        CrashConsentProvider(
          consentService: _consentService,
          analyticsGranted: () =>
              _consent.state.isGranted(ConsentPurpose.analytics),
        ),
      );

      final admob = config.admob;
      if (admob != null) {
        final ads = AdsService();
        _ads = ads;
        if (config.adsBlockedByPremium != null) {
          ads.setPremiumBlocks(config.adsBlockedByPremium!());
        }
        _registry.register(ads);
        _appOpen = AppOpenController(ids: admob, adsService: ads);
        _interstitial = InterstitialController(ids: admob, adsService: ads);
        _rewarded = RewardedController(ids: admob, adsService: ads);
      }

      await _registry.bind(_consent.stream, _consent.state);
      _bootstrapped = true;
      return const Ok(null);
    } catch (e, st) {
      CoreLogger.d('bootstrap failed', e, st);
      return Err('bootstrap failed: $e', e);
    }
  }

  /// Apply privacy-choices toggles and persist. Registry reacts via stream.
  static Future<void> applyPrivacyChoices({
    required bool analyticsGranted,
    required bool crashDiagnosticsGranted,
  }) {
    _ensureBootstrapped();
    return _consent.applyPrivacyChoices(
      analyticsGranted: analyticsGranted,
      crashDiagnosticsGranted: crashDiagnosticsGranted,
    );
  }

  /// Run UMP gather, persist flags, update ads eligibility. Never throws.
  static Future<UmpGatherResult> gatherUmpConsent() async {
    _ensureBootstrapped();
    try {
      final result = await _ump.gatherConsent();
      await _consent.applyUmpResult(
        canRequestAds: result.canRequestAds,
        flowCompleted: result.ready,
        adsPersonalized: result.canRequestAds,
      );
      if (_config.enableAtt && result.ready) {
        final tracking = await _att.requestTracking();
        await _consent.applyTracking(tracking);
      }
      if (_config.adsBlockedByPremium != null) {
        AdsEligibility.instance
            .setPremiumBlocks(_config.adsBlockedByPremium!());
      }
      return result;
    } catch (e, st) {
      CoreLogger.d('gatherUmpConsent failed', e, st);
      return const UmpGatherResult(
        ready: false,
        canRequestAds: false,
        status: UmpConsentStatus.unknown,
      );
    }
  }

  /// Mark onboarding finished in prefs.
  static Future<void> completeOnboarding() {
    _ensureBootstrapped();
    return _onboarding.setComplete(true);
  }

  /// Accept a legal document version.
  static Future<void> acceptLegal(String docId, String version) {
    _ensureBootstrapped();
    return _legal.accept(docId, version);
  }

  static Future<bool> needsLegal(String docId, String currentVersion) {
    _ensureBootstrapped();
    return _legal.needsConsent(docId, currentVersion);
  }

  /// Test / reset helper. Not for production UI.
  static Future<void> debugResetForTests() async {
    if (!_bootstrapped) return;
    await _registry.dispose();
    await _consent.dispose();
    _ads = null;
    _appOpen = null;
    _interstitial = null;
    _rewarded = null;
    _bootstrapped = false;
  }

  static void _ensureBootstrapped() {
    assert(_bootstrapped, 'Call CoreKit.bootstrap() before using CoreKit.*');
  }
}
