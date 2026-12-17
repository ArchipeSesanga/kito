/// What the PickupChecker needs to know from this phone. An interface, so the
/// rules don't depend on the database.
abstract interface class PickupRecords {
  /// When this phone last synced, and for which centre. Null if it never has.
  Future<({String centreId, DateTime at})?> lastSync();

  /// Has the parent cancelled this code?
  Future<bool> isCancelled(String codeId);

  /// Was this code already used on this phone?
  Future<bool> isUsed(String codeId);

  /// Null when the child is not on this phone yet.
  Future<String?> childName(String childId);
}
