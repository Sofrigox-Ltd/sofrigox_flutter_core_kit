import 'dart:async';

import '../consent/consent_state.dart';
import '../core/core_logger.dart';
import 'service_provider.dart';

/// Listens to [ConsentState] and enables/disables registered [ServiceProvider]s.
class ProviderRegistry {
  ProviderRegistry();

  final List<ServiceProvider> _providers = [];
  final Set<String> _enabled = {};
  StreamSubscription<ConsentState>? _sub;
  ConsentState _last = ConsentState.disabled();

  void register(ServiceProvider provider) {
    if (_providers.any((p) => p.id == provider.id)) return;
    _providers.add(provider);
  }

  void registerAll(Iterable<ServiceProvider> providers) {
    for (final p in providers) {
      register(p);
    }
  }

  /// Start reacting to consent changes. Applies [initial] immediately.
  Future<void> bind(Stream<ConsentState> stream, ConsentState initial) async {
    await _apply(initial);
    await _sub?.cancel();
    _sub = stream.listen(_apply);
  }

  Future<void> _apply(ConsentState state) async {
    _last = state;
    for (final provider in _providers) {
      final shouldEnable = state.requiresMet(provider.requires);
      final isOn = _enabled.contains(provider.id);
      try {
        if (shouldEnable && !isOn) {
          await provider.enable();
          _enabled.add(provider.id);
          CoreLogger.d('enabled ${provider.id}');
        } else if (!shouldEnable && isOn) {
          await provider.disable();
          _enabled.remove(provider.id);
          CoreLogger.d('disabled ${provider.id}');
        }
      } catch (e, st) {
        CoreLogger.d('provider ${provider.id} failed', e, st);
      }
    }
  }

  /// Force re-evaluate against last known state (e.g. after late register).
  Future<void> refresh() => _apply(_last);

  bool isEnabled(String id) => _enabled.contains(id);

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
