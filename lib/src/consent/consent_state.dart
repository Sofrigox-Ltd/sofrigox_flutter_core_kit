import 'consent_purpose.dart';

/// Immutable snapshot of all consent purposes + UMP ad-request flag.
class ConsentState {
  const ConsentState({
    required this.purposes,
    this.canRequestAds = false,
    this.privacyChoicesAnswered = false,
    this.umpFlowCompleted = false,
  });

  factory ConsentState.disabled() => ConsentState(
        purposes: {
          for (final p in ConsentPurpose.values) p: ConsentStatus.unknown,
        },
      );

  final Map<ConsentPurpose, ConsentStatus> purposes;
  final bool canRequestAds;
  final bool privacyChoicesAnswered;
  final bool umpFlowCompleted;

  ConsentStatus statusOf(ConsentPurpose purpose) =>
      purposes[purpose] ?? ConsentStatus.unknown;

  bool isGranted(ConsentPurpose purpose) =>
      statusOf(purpose) == ConsentStatus.granted;

  bool requiresMet(Set<ConsentPurpose> required) {
    if (required.isEmpty) return true;
    return required.every(isGranted);
  }

  ConsentState copyWith({
    Map<ConsentPurpose, ConsentStatus>? purposes,
    bool? canRequestAds,
    bool? privacyChoicesAnswered,
    bool? umpFlowCompleted,
  }) {
    return ConsentState(
      purposes: purposes ?? Map.unmodifiable(this.purposes),
      canRequestAds: canRequestAds ?? this.canRequestAds,
      privacyChoicesAnswered:
          privacyChoicesAnswered ?? this.privacyChoicesAnswered,
      umpFlowCompleted: umpFlowCompleted ?? this.umpFlowCompleted,
    );
  }

  ConsentState withPurpose(ConsentPurpose purpose, ConsentStatus status) {
    final next = Map<ConsentPurpose, ConsentStatus>.of(purposes);
    next[purpose] = status;
    return copyWith(purposes: Map.unmodifiable(next));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsentState &&
          canRequestAds == other.canRequestAds &&
          privacyChoicesAnswered == other.privacyChoicesAnswered &&
          umpFlowCompleted == other.umpFlowCompleted &&
          _mapEquals(purposes, other.purposes);

  @override
  int get hashCode => Object.hash(
        canRequestAds,
        privacyChoicesAnswered,
        umpFlowCompleted,
        Object.hashAll(purposes.entries.map((e) => Object.hash(e.key, e.value))),
      );

  static bool _mapEquals(
    Map<ConsentPurpose, ConsentStatus> a,
    Map<ConsentPurpose, ConsentStatus> b,
  ) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      if (b[e.key] != e.value) return false;
    }
    return true;
  }
}
