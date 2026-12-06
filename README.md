# sofrigox_flutter_core_kit

Unified Flutter entry point for first-launch onboarding, privacy consent
(analytics / crash), Google UMP + ATT, runtime permissions, and AdMob.

Author: Sofrigox LTD · License: Apache-2.0

## Quick start

```dart
WidgetsFlutterBinding.ensureInitialized();
// Host initializes Firebase before bootstrap when using the default backend.
await CoreKit.bootstrap(CoreKitConfig(
  legal: [LegalDocument(id: 'terms', version: '2026-12-01')],
  admob: AdMobIds(
    androidAppId: '...',
    iosAppId: '...',
    androidBanner: '...',
    iosBanner: '...',
    androidAppOpen: '...',
    iosAppOpen: '...',
  ),
  adsBlockedByPremium: () => false,
  enableAtt: true,
));

runApp(MaterialApp(
  home: LaunchGate(
    steps: [ /* legal / onboarding / privacy / ump */ ],
    child: MyAppShell(),
  ),
));
```

Nothing SDK-side starts until `ConsentState` grants the matching purposes.
`ProviderRegistry` enables/disables registered `ServiceProvider`s on the
consent stream. Analytics `logEvent` is a silent no-op when denied.

## Public API

| Entry | Role |
|-------|------|
| `CoreKit.bootstrap` | Idempotent setup; never blocks `runApp` on UMP errors |
| `CoreKit.applyPrivacyChoices` | Persist analytics/crash toggles |
| `CoreKit.gatherUmpConsent` | UMP gather + optional ATT |
| `CoreKit.permissions.ensure` | Check / request one permission |
| `CoreKit.analytics` | No-op-safe event logging |
| `CoreKit.ads` / banner / app-open / interstitial / rewarded | Consent-gated ads |
| `LaunchGate` | Ordered first-launch UI without Riverpod |
| `PrivacyChoicesPanel` / `OnboardingFlowView` | Reusable UI |

Storage uses `SharedPreferencesAsync` with prefix `sofrigox.core.`
(legal versions, consent purposes, onboarding complete).

## Example

See [`example/`](example/). Switch `DemoMode` in `example/lib/main.dart`:

- `allGranted` — privacy + ads allowed
- `allDenied` — analytics/crash/ads denied (providers stay off)
- `eeaUmp` — UMP step shown until completed

## Migration from sofrigox_flutter_consent / onboarding

Those packages re-export the absorbed APIs from this kit during the
transition. Prefer depending on `sofrigox_flutter_core_kit` directly.
