import '../ads/admob_ids.dart';
import '../att/att_gateway.dart';
import '../consent/consent_backend.dart';
import '../consent/consent_repository.dart';
import '../legal/legal_document.dart';
import '../legal/legal_repository.dart';
import '../legal/onboarding_repository.dart';
import '../permissions/app_permission.dart';
import '../ump/ump_gateway.dart';

/// Configuration for [CoreKit.bootstrap].
class CoreKitConfig {
  const CoreKitConfig({
    this.legal = const [],
    this.admob,
    this.enableAtt = true,
    this.adsBlockedByPremium,
    this.consentBackend,
    this.consentRepository,
    this.legalRepository,
    this.onboardingRepository,
    this.umpGateway,
    this.attGateway,
    this.permissionsInOnboarding = const [],
    this.umpDebugSettings,
  });

  /// Documents that must be accepted (version != stored) before continuing.
  final List<LegalDocument> legal;

  /// When null, ads subsystem is not registered.
  final AdMobIds? admob;

  /// Request ATT on iOS after UMP (after host explanatory UI if any).
  final bool enableAtt;

  /// Host premium gate — when true, ads eligibility is blocked.
  final bool Function()? adsBlockedByPremium;

  final ConsentBackend? consentBackend;
  final ConsentRepository? consentRepository;
  final LegalRepository? legalRepository;
  final OnboardingRepository? onboardingRepository;
  final UmpGateway? umpGateway;
  final AttGateway? attGateway;

  /// Permissions the host may request during onboarding via [PermissionService].
  final List<AppPermission> permissionsInOnboarding;

  /// Optional UMP debug geography / test devices (debug only).
  final Object? umpDebugSettings;
}
