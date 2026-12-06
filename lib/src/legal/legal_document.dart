/// A versioned legal document the host must show before the app continues.
class LegalDocument {
  const LegalDocument({
    required this.id,
    required this.version,
    this.url,
    this.title,
  });

  /// Stable id, e.g. `terms` or `privacy`.
  final String id;

  /// Date or semver string; compared with `!=` (rollback forces re-accept).
  final String version;

  final String? url;
  final String? title;
}
