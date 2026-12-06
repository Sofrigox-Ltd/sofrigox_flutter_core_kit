import 'package:flutter/material.dart';

const Color kOnboardingAccent = Color(0xFF0A84FF);
const Color kOnboardingAccentDeep = Color(0xFF007AFF);
const double kOnboardingButtonMaxWidth = 420;

class OnboardingGradientMark extends StatelessWidget {
  const OnboardingGradientMark({
    super.key,
    this.size = 88,
    this.child,
  });

  final double size;
  final Widget? child;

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
            color: kOnboardingAccentDeep.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: child ??
          Text(
            'A',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.48,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
    );
  }
}

class OnboardingHeroIcon extends StatelessWidget {
  const OnboardingHeroIcon({
    super.key,
    required this.icon,
    this.size = 112,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return OnboardingGradientMark(
      size: size,
      child: Icon(icon, color: Colors.white, size: size * 0.42),
    );
  }
}

class OnboardingPageScaffold extends StatelessWidget {
  const OnboardingPageScaffold({
    super.key,
    required this.illustration,
    required this.title,
    required this.subtitle,
    this.bottom,
  });

  final Widget illustration;
  final String title;
  final String subtitle;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  illustration,
                  const SizedBox(height: 36),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      height: 1.15,
                      color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                      color: scheme.onSurface.withValues(alpha: 0.62),
                    ),
                  ),
                  if (bottom != null) ...[
                    const SizedBox(height: 28),
                    bottom!,
                  ],
                  const Spacer(flex: 3),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class OnboardingProgressDots extends StatelessWidget {
  const OnboardingProgressDots({
    super.key,
    required this.count,
    required this.index,
  });

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: active
                ? kOnboardingAccent
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.18),
          ),
        );
      }),
    );
  }
}

class OnboardingPrimaryButton extends StatelessWidget {
  const OnboardingPrimaryButton({
    super.key,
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
        constraints: const BoxConstraints(maxWidth: kOnboardingButtonMaxWidth),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: loading ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: kOnboardingAccent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: kOnboardingAccent.withValues(alpha: 0.45),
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

class OnboardingThemeCard extends StatelessWidget {
  const OnboardingThemeCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.previewLight,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool previewLight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final previewBg = previewLight ? const Color(0xFFF2F2F7) : const Color(0xFF1C1C1E);
    final previewFg = previewLight ? const Color(0xFF1C1C1E) : Colors.white;
    final borderColor = selected
        ? kOnboardingAccent
        : (isDark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: selected ? 2.5 : 1.2,
            ),
            color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: kOnboardingAccent.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Container(
                height: 72,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: previewFg, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? kOnboardingAccent
                      : (isDark ? Colors.white : const Color(0xFF1C1C1E)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
