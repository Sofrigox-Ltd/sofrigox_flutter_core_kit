import 'package:flutter/material.dart';
import 'package:sofrigox_flutter_core_kit/sofrigox_flutter_core_kit.dart';

/// Demo modes for the example app.
enum DemoMode {
  allGranted,
  allDenied,
  eeaUmp,
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const mode = DemoMode.allGranted; // switch: allDenied / eeaUmp

  await CoreKit.bootstrap(
    CoreKitConfig(
      legal: const [
        LegalDocument(id: 'terms', version: '2026-12-01'),
      ],
      consentBackend: _NoOpConsentBackend(),
      consentRepository: _MemConsentRepo(),
      legalRepository: _MemLegalRepo(),
      onboardingRepository: _MemOnboardingRepo(),
      umpGateway: UmpGateway(isSupportedPlatform: () => false),
      attGateway: AttGateway(isIos: () => false),
      enableAtt: false,
    ),
  );

  // Seed mode-specific consent without waiting for UI when demonstrating.
  switch (mode) {
    case DemoMode.allGranted:
      await CoreKit.acceptLegal('terms', '2026-12-01');
      await CoreKit.completeOnboarding();
      await CoreKit.applyPrivacyChoices(
        analyticsGranted: true,
        crashDiagnosticsGranted: true,
      );
      await CoreKit.consent.applyUmpResult(
        canRequestAds: true,
        flowCompleted: true,
        adsPersonalized: true,
      );
    case DemoMode.allDenied:
      await CoreKit.acceptLegal('terms', '2026-12-01');
      await CoreKit.completeOnboarding();
      await CoreKit.applyPrivacyChoices(
        analyticsGranted: false,
        crashDiagnosticsGranted: false,
      );
      await CoreKit.consent.applyUmpResult(
        canRequestAds: false,
        flowCompleted: true,
      );
    case DemoMode.eeaUmp:
      // Leave UMP incomplete so LaunchGate shows the UMP step.
      await CoreKit.acceptLegal('terms', '2026-12-01');
      await CoreKit.completeOnboarding();
      await CoreKit.applyPrivacyChoices(
        analyticsGranted: true,
        crashDiagnosticsGranted: true,
      );
  }

  runApp(CoreKitExampleApp(mode: mode));
}

class CoreKitExampleApp extends StatelessWidget {
  const CoreKitExampleApp({super.key, required this.mode});

  final DemoMode mode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Core Kit Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0A84FF)),
        useMaterial3: true,
      ),
      home: LaunchGate(
        steps: [
          LaunchStep(
            id: LaunchStepId.legal,
            isComplete: () async =>
                !(await CoreKit.needsLegal('terms', '2026-12-01')),
            builder: (context, onCompleted) => _SimpleStepPage(
              title: 'Terms',
              body: 'Accept terms v2026-12-01 to continue.',
              actionLabel: 'Accept',
              onAction: () async {
                await CoreKit.acceptLegal('terms', '2026-12-01');
                onCompleted();
              },
            ),
          ),
          LaunchStep(
            id: LaunchStepId.onboarding,
            isComplete: () => CoreKit.onboarding.isComplete(),
            builder: (context, onCompleted) => OnboardingFlowView(
              strings: const OnboardingStrings(
                skip: 'Skip',
                next: 'Next',
                notNow: 'Not now',
                enableNotifications: 'Enable notifications',
              ),
              introPages: const [
                OnboardingIntroData(
                  icon: Icons.bolt,
                  title: 'Welcome',
                  subtitle: 'Core Kit demo onboarding.',
                ),
              ],
              extraPages: const [],
              onComplete: () async {
                await CoreKit.completeOnboarding();
                onCompleted();
              },
            ),
          ),
          LaunchStep(
            id: LaunchStepId.privacyChoices,
            isComplete: () async =>
                CoreKit.consentState.privacyChoicesAnswered,
            builder: (context, onCompleted) => PrivacyChoicesPanel(
              strings: _demoConsentStrings,
              initialAnalytics: false,
              initialCrashDiagnostics: false,
              onOpenPrivacy: () async => true,
              onSave: ({
                required analyticsGranted,
                required crashDiagnosticsGranted,
              }) async {
                await CoreKit.applyPrivacyChoices(
                  analyticsGranted: analyticsGranted,
                  crashDiagnosticsGranted: crashDiagnosticsGranted,
                );
                onCompleted();
              },
            ),
          ),
          if (mode == DemoMode.eeaUmp)
            LaunchStep(
              id: LaunchStepId.ump,
              isComplete: () async => CoreKit.consentState.umpFlowCompleted,
              builder: (context, onCompleted) => _SimpleStepPage(
                title: 'Ads consent (UMP)',
                body:
                    'Simulated EEA form. Allow ads to mark UMP complete.',
                actionLabel: 'Allow ads',
                secondaryLabel: 'Deny ads',
                onAction: () async {
                  await CoreKit.consent.applyUmpResult(
                    canRequestAds: true,
                    flowCompleted: true,
                    adsPersonalized: true,
                  );
                  onCompleted();
                },
                onSecondary: () async {
                  await CoreKit.consent.applyUmpResult(
                    canRequestAds: false,
                    flowCompleted: true,
                  );
                  onCompleted();
                },
              ),
            ),
        ],
        child: HomePage(mode: mode),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.mode});

  final DemoMode mode;

  @override
  Widget build(BuildContext context) {
    final state = CoreKit.consentState;
    return Scaffold(
      appBar: AppBar(title: Text('Mode: ${mode.name}')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('privacyAnswered: ${state.privacyChoicesAnswered}'),
          Text('analytics: ${state.statusOf(ConsentPurpose.analytics)}'),
          Text('crash: ${state.statusOf(ConsentPurpose.crashReporting)}'),
          Text('adsBasic: ${state.statusOf(ConsentPurpose.adsBasic)}'),
          Text('canRequestAds: ${state.canRequestAds}'),
          Text('umpDone: ${state.umpFlowCompleted}'),
          const SizedBox(height: 16),
          Text(
            'Analytics logEvent is '
            '${CoreKit.analytics.isEnabled ? "LIVE" : "no-op"}',
          ),
          FilledButton(
            onPressed: () async {
              await CoreKit.analytics.logEvent('demo_tap');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      CoreKit.analytics.isEnabled
                          ? 'Event sent (or attempted)'
                          : 'No-op (analytics denied)',
                    ),
                  ),
                );
              }
            },
            child: const Text('logEvent(demo_tap)'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final result = await CoreKit.permissions.ensure(
                AppPermission.notifications,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('notifications: $result')),
                );
              }
            },
            child: const Text('permissions.ensure(notifications)'),
          ),
        ],
      ),
    );
  }
}

class _SimpleStepPage extends StatelessWidget {
  const _SimpleStepPage({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String body;
  final String actionLabel;
  final Future<void> Function() onAction;
  final String? secondaryLabel;
  final Future<void> Function()? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(body),
              const Spacer(),
              FilledButton(
                onPressed: () => onAction(),
                child: Text(actionLabel),
              ),
              if (secondaryLabel != null && onSecondary != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => onSecondary!(),
                  child: Text(secondaryLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const _demoConsentStrings = ConsentStrings(
  title: 'Privacy choices',
  subtitle: 'Choose what this demo may collect.',
  analyticsTitle: 'Analytics',
  analyticsSubtitle: 'Usage events',
  analyticsInfo: 'Demo analytics toggle.',
  crashTitle: 'Crash reports',
  crashSubtitle: 'Diagnostics',
  crashInfo: 'Demo crash toggle.',
  saveLabel: 'Save',
  privacyFooterBefore: 'See our ',
  privacyPolicyLabel: 'Privacy Policy',
  privacyFooterAfter: '.',
  infoDismiss: 'OK',
  infoTooltip: 'Info',
  linkOpenFailed: 'Could not open link',
);

class _NoOpConsentBackend implements ConsentBackend {
  @override
  Future<void> applyConsent({
    required bool analyticsGranted,
    required bool crashDiagnosticsGranted,
  }) async {}

  @override
  void syncFatalErrorHandlers(bool crashDiagnosticsGranted) {}
}

class _MemConsentRepo implements ConsentRepository {
  ConsentState _state = ConsentState.disabled();

  @override
  Future<ConsentState> load() async => _state;

  @override
  Future<void> save(ConsentState state) async => _state = state;
}

class _MemLegalRepo implements LegalRepository {
  final Map<String, String> _v = {};

  @override
  Future<void> accept(String docId, String version) async =>
      _v[docId] = version;

  @override
  Future<String?> acceptedVersion(String docId) async => _v[docId];

  @override
  Future<bool> needsConsent(String docId, String currentVersion) async =>
      _v[docId] != currentVersion;
}

class _MemOnboardingRepo implements OnboardingRepository {
  bool _done = false;

  @override
  Future<bool> isComplete() async => _done;

  @override
  Future<void> setComplete(bool value) async => _done = value;
}
