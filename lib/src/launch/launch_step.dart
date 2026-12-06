import 'package:flutter/widgets.dart';

/// Ordered first-launch / consent steps for [LaunchGate].
enum LaunchStepId {
  legal,
  onboarding,
  privacyChoices,
  ump,
  att,
  ready,
}

/// Host-provided builder for a single launch step.
typedef LaunchStepBuilder = Widget Function(
  BuildContext context,
  VoidCallback onCompleted,
);

class LaunchStep {
  const LaunchStep({
    required this.id,
    required this.builder,
    this.isComplete,
  });

  final LaunchStepId id;
  final LaunchStepBuilder builder;

  /// When null, the step is treated as incomplete until [onCompleted] fires
  /// in the current session (and host persists via callbacks).
  final Future<bool> Function()? isComplete;
}
