/// Names that must never leave the phone inside an error report.
/// Filled from the children in the local (encrypted) register and the
/// signed-in user's own name. Kept in memory, so the scrubber never waits.
class SensitiveNames {
  SensitiveNames._();

  static final Set<String> _names = {};

  /// Replace the whole list (after a sync or login).
  static void replaceWith(Iterable<String> names) {
    _names
      ..clear()
      ..addAll(names.map((n) => n.trim()).where((n) => n.length >= 2));
  }

  /// Forget everything (on logout).
  static void clear() => _names.clear();

  static Set<String> get current => Set.unmodifiable(_names);
}