import 'package:flutter/material.dart';

import 'onboarding_models.dart';
import 'onboarding_widgets.dart';

/// Configurable first-launch PageView flow.
///
/// Host apps supply intro pages plus optional custom pages (theme,
/// notifications, …) and handle persistence via callbacks.
class OnboardingFlowView extends StatefulWidget {
  const OnboardingFlowView({
    super.key,
    required this.strings,
    required this.introPages,
    required this.extraPages,
    required this.onComplete,
    this.onEnableNotifications,
    this.initialPage = 0,
    this.onInitialPageConsumed,
    this.notificationsPageIndex,
  });

  final OnboardingStrings strings;
  final List<OnboardingIntroData> introPages;

  /// Pages after intros (e.g. theme, notifications), in order.
  final List<Widget> extraPages;

  final Future<void> Function() onComplete;

  /// When set and user is on [notificationsPageIndex], primary CTA calls this
  /// instead of [onComplete]. Typically requests permission then completes.
  final Future<void> Function()? onEnableNotifications;

  final int initialPage;

  /// Called once after applying [initialPage] (e.g. clear a resume provider).
  final VoidCallback? onInitialPageConsumed;

  /// Index of the notifications page within the full page list
  /// (`introPages.length + extraPages.index`). When null, no special
  /// notifications CTA is shown.
  final int? notificationsPageIndex;

  @override
  State<OnboardingFlowView> createState() => _OnboardingFlowViewState();
}

class _OnboardingFlowViewState extends State<OnboardingFlowView> {
  late final PageController _controller;
  late int _index;
  bool _busy = false;

  int get _pageCount => widget.introPages.length + widget.extraPages.length;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPage.clamp(0, _pageCount - 1);
    _index = initial;
    _controller = PageController(initialPage: initial);
    if (widget.onInitialPageConsumed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onInitialPageConsumed!();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isIntro => _index < widget.introPages.length;

  bool get _isNotifications =>
      widget.notificationsPageIndex != null &&
      _index == widget.notificationsPageIndex;

  Future<void> _animateTo(int page) async {
    await _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _next() async {
    if (_busy) return;
    if (_index < _pageCount - 1) {
      await _animateTo(_index + 1);
      return;
    }
    await _finish();
  }

  Future<void> _skipIntros() async {
    if (_busy || !_isIntro) return;
    await _animateTo(widget.introPages.length);
  }

  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onComplete();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enableNotifications() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onEnableNotifications?.call();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF8F8FA);

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0 && !_busy) {
          _animateTo(_index - 1);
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
                      if (_index > 0)
                        IconButton(
                          onPressed:
                              _busy ? null : () => _animateTo(_index - 1),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          iconSize: 18,
                        )
                      else
                        const SizedBox(width: 48),
                      const Spacer(),
                      if (_isIntro)
                        TextButton(
                          onPressed: _busy ? null : _skipIntros,
                          child: Text(
                            strings.skip,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.55),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: _busy
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    for (final data in widget.introPages)
                      OnboardingIntroPage(data: data),
                    ...widget.extraPages,
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                child: Column(
                  children: [
                    OnboardingProgressDots(count: _pageCount, index: _index),
                    const SizedBox(height: 22),
                    if (_isNotifications &&
                        widget.onEnableNotifications != null) ...[
                      OnboardingPrimaryButton(
                        label: strings.enableNotifications,
                        loading: _busy,
                        onPressed: _enableNotifications,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _finish,
                        child: Text(
                          strings.notNow,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ] else
                      OnboardingPrimaryButton(
                        label: strings.next,
                        loading: _busy,
                        onPressed: _next,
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

class OnboardingIntroPage extends StatelessWidget {
  const OnboardingIntroPage({super.key, required this.data});

  final OnboardingIntroData data;

  @override
  Widget build(BuildContext context) {
    return OnboardingPageScaffold(
      illustration: OnboardingHeroIcon(icon: data.icon),
      title: data.title,
      subtitle: data.subtitle,
    );
  }
}
