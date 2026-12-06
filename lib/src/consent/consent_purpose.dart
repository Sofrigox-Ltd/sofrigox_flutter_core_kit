/// Processing purposes gated by user consent / UMP / ATT.
enum ConsentPurpose {
  analytics,
  crashReporting,
  adsBasic,
  adsPersonalized,
  tracking,
}

/// Per-purpose grant state.
enum ConsentStatus {
  unknown,
  granted,
  denied,
}
