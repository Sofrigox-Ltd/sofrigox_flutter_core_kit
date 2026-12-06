import 'package:flutter/material.dart';

/// Localized chrome strings for [OnboardingFlowView].
class OnboardingStrings {
  const OnboardingStrings({
    required this.skip,
    required this.next,
    required this.notNow,
    required this.enableNotifications,
  });

  final String skip;
  final String next;
  final String notNow;
  final String enableNotifications;
}

class OnboardingIntroData {
  const OnboardingIntroData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}
