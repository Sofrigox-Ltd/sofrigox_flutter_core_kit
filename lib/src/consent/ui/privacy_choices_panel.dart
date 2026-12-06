import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'consent_strings.dart';

const Color kConsentAccent = Color(0xFF0A84FF);
const Color kConsentAccentDeep = Color(0xFF007AFF);
const double _kButtonMaxWidth = 420;

typedef ConsentSaveCallback = Future<void> Function({
  required bool analyticsGranted,
  required bool crashDiagnosticsGranted,
});

/// Privacy choices UI without app-specific Riverpod / l10n dependencies.
class PrivacyChoicesPanel extends StatefulWidget {
  const PrivacyChoicesPanel({
    super.key,
    required this.strings,
    required this.initialAnalytics,
    required this.initialCrashDiagnostics,
    required this.onSave,
    required this.onOpenPrivacy,
    this.onBack,
    this.popOnSave = false,
    this.allowPop = false,
  });

  final ConsentStrings strings;
  final bool initialAnalytics;
  final bool initialCrashDiagnostics;
  final ConsentSaveCallback onSave;
  final Future<bool> Function() onOpenPrivacy;
  final VoidCallback? onBack;
  final bool popOnSave;
  final bool allowPop;

  @override
  State<PrivacyChoicesPanel> createState() => _PrivacyChoicesPanelState();
}

class _PrivacyChoicesPanelState extends State<PrivacyChoicesPanel> {
  late bool _analyticsEnabled;
  late bool _crashDiagnosticsEnabled;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _analyticsEnabled = widget.initialAnalytics;
    _crashDiagnosticsEnabled = widget.initialCrashDiagnostics;
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onSave(
        analyticsGranted: _analyticsEnabled,
        crashDiagnosticsGranted: _crashDiagnosticsEnabled,
      );
      if (widget.popOnSave && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPrivacy() async {
    final ok = await widget.onOpenPrivacy();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.linkOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF8F8FA);
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: widget.allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.allowPop) {
          widget.onBack?.call();
        }
      },
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      if (widget.onBack != null)
                        IconButton(
                          onPressed: _busy ? null : widget.onBack,
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          iconSize: 18,
                        )
                      else
                        const SizedBox(width: 48),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: Column(
                    children: [
                      const _ConsentHeroIcon(
                        icon: Icons.shield_outlined,
                        size: 96,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        strings.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                          height: 1.15,
                          color:
                              isDark ? Colors.white : const Color(0xFF1C1C1E),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        strings.subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                          color: scheme.onSurface.withValues(alpha: 0.62),
                        ),
                      ),
                      const SizedBox(height: 28),
                      _ConsentToggleCard(
                        title: strings.analyticsTitle,
                        subtitle: strings.analyticsSubtitle,
                        info: strings.analyticsInfo,
                        infoDismiss: strings.infoDismiss,
                        infoTooltip: strings.infoTooltip,
                        value: _analyticsEnabled,
                        enabled: !_busy,
                        onChanged: (v) =>
                            setState(() => _analyticsEnabled = v),
                      ),
                      const SizedBox(height: 12),
                      _ConsentToggleCard(
                        title: strings.crashTitle,
                        subtitle: strings.crashSubtitle,
                        info: strings.crashInfo,
                        infoDismiss: strings.infoDismiss,
                        infoTooltip: strings.infoTooltip,
                        value: _crashDiagnosticsEnabled,
                        enabled: !_busy,
                        onChanged: (v) =>
                            setState(() => _crashDiagnosticsEnabled = v),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
                child: Column(
                  children: [
                    _ConsentPrimaryButton(
                      label: strings.saveLabel,
                      loading: _busy,
                      onPressed: _save,
                    ),
                    const SizedBox(height: 20),
                    _ConsentPrivacyLink(
                      strings: strings,
                      onOpen: _openPrivacy,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentHeroIcon extends StatelessWidget {
  const _ConsentHeroIcon({required this.icon, this.size = 112});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5AC8FA),
            Color(0xFF007AFF),
            Color(0xFF5856D6),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: kConsentAccentDeep.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white, size: size * 0.42),
    );
  }
}

class _ConsentPrimaryButton extends StatelessWidget {
  const _ConsentPrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _kButtonMaxWidth),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: loading ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: kConsentAccent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: kConsentAccent.withValues(alpha: 0.45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Text(label),
          ),
        ),
      ),
    );
  }
}

class _ConsentPrivacyLink extends StatefulWidget {
  const _ConsentPrivacyLink({required this.strings, required this.onOpen});

  final ConsentStrings strings;
  final VoidCallback onOpen;

  @override
  State<_ConsentPrivacyLink> createState() => _ConsentPrivacyLinkState();
}

class _ConsentPrivacyLinkState extends State<_ConsentPrivacyLink> {
  late final TapGestureRecognizer _privacyTap;

  @override
  void initState() {
    super.initState();
    _privacyTap = TapGestureRecognizer()..onTap = widget.onOpen;
  }

  @override
  void dispose() {
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final scheme = Theme.of(context).colorScheme;
    final bodyStyle = TextStyle(
      fontSize: 12,
      height: 1.35,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.1,
      color: scheme.onSurface.withValues(alpha: 0.45),
    );
    final linkStyle = bodyStyle.copyWith(color: kConsentAccent);

    return Column(
      children: [
        const Icon(Icons.privacy_tip, size: 22, color: kConsentAccent),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: bodyStyle,
            children: [
              TextSpan(text: strings.privacyFooterBefore),
              TextSpan(
                text: strings.privacyPolicyLabel,
                style: linkStyle,
                recognizer: _privacyTap,
              ),
              TextSpan(text: strings.privacyFooterAfter),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ConsentToggleCard extends StatelessWidget {
  const _ConsentToggleCard({
    required this.title,
    required this.subtitle,
    required this.info,
    required this.infoDismiss,
    required this.infoTooltip,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final String info;
  final String infoDismiss;
  final String infoTooltip;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  Future<void> _showInfo(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(info),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(infoDismiss),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      color: scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showInfo(context),
              icon: Icon(
                Icons.help_outline_rounded,
                size: 22,
                color: scheme.onSurface.withValues(alpha: 0.45),
              ),
              tooltip: infoTooltip,
              visualDensity: VisualDensity.compact,
            ),
            Switch.adaptive(
              value: value,
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      ),
    );
  }
}
