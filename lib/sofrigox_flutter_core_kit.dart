/// Sofrigox Flutter Core Kit — onboarding, consent, UMP/ATT, permissions, ads.
library;

// Core
export 'src/core/core_kit.dart';
export 'src/core/core_kit_config.dart';
export 'src/core/result.dart';

// Consent
export 'src/consent/consent_purpose.dart';
export 'src/consent/consent_state.dart';
export 'src/consent/consent_repository.dart';
export 'src/consent/consent_coordinator.dart';
export 'src/consent/consent_backend.dart';
export 'src/consent/consent_service.dart';
export 'src/consent/firebase_consent_backend.dart';
export 'src/consent/ui/consent_strings.dart';
export 'src/consent/ui/privacy_choices_panel.dart';

// Legal / onboarding persistence
export 'src/legal/legal_document.dart';
export 'src/legal/legal_repository.dart';
export 'src/legal/onboarding_repository.dart';

// Providers
export 'src/providers/service_provider.dart';
export 'src/providers/provider_registry.dart';

// Analytics / crash
export 'src/analytics/analytics_service.dart';
export 'src/analytics/firebase_analytics_service.dart';
export 'src/crash/crash_reporter.dart';

// UMP / ATT
export 'src/ump/ump_gateway.dart';
export 'src/att/att_gateway.dart';

// Permissions
export 'src/permissions/app_permission.dart';
export 'src/permissions/permission_service.dart';

// Onboarding UI
export 'src/onboarding/onboarding_models.dart';
export 'src/onboarding/onboarding_widgets.dart';
export 'src/onboarding/onboarding_flow_view.dart';

// Ads
export 'src/ads/admob_ids.dart';
export 'src/ads/ads_eligibility.dart';
export 'src/ads/ads_service.dart';
export 'src/ads/banner_ad_widget.dart';
export 'src/ads/app_open_controller.dart';
export 'src/ads/fullscreen_ad_controller.dart';

// Launch / MVVM
export 'src/launch/launch_step.dart';
export 'src/launch/launch_gate.dart';
export 'src/mvvm/view_state.dart';
export 'src/mvvm/base_view_model.dart';
