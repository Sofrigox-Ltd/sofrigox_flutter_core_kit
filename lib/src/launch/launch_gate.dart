import 'package:flutter/material.dart';

import 'launch_step.dart';

/// Sequential gate: shows the first incomplete [LaunchStep], then [child].
///
/// Persistence lives in host callbacks / kit repositories — this widget only
/// orchestrates UI order without Riverpod.
class LaunchGate extends StatefulWidget {
  const LaunchGate({
    super.key,
    required this.steps,
    required this.child,
    this.switchDuration = const Duration(milliseconds: 420),
  });

  final List<LaunchStep> steps;
  final Widget child;
  final Duration switchDuration;

  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<LaunchGate> {
  int _index = 0;
  bool _resolving = true;
  final Set<LaunchStepId> _sessionDone = {};

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant LaunchGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.steps != widget.steps) {
      _resolve();
    }
  }

  Future<void> _resolve() async {
    setState(() => _resolving = true);
    var i = 0;
    for (; i < widget.steps.length; i++) {
      final step = widget.steps[i];
      if (_sessionDone.contains(step.id)) continue;
      final complete = step.isComplete;
      if (complete != null && await complete()) continue;
      break;
    }
    if (!mounted) return;
    setState(() {
      _index = i;
      _resolving = false;
    });
  }

  void _onStepCompleted(LaunchStep step) {
    _sessionDone.add(step.id);
    _resolve();
  }

  @override
  Widget build(BuildContext context) {
    if (_resolving) {
      return const SizedBox.expand(
        child: ColoredBox(
          color: Color(0xFFF8F8FA),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final Widget page;
    if (_index >= widget.steps.length) {
      page = KeyedSubtree(
        key: const ValueKey('corekit.ready'),
        child: widget.child,
      );
    } else {
      final step = widget.steps[_index];
      page = KeyedSubtree(
        key: ValueKey('corekit.${step.id.name}'),
        child: step.builder(context, () => _onStepCompleted(step)),
      );
    }

    return AnimatedSwitcher(
      duration: widget.switchDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: page,
    );
  }
}
