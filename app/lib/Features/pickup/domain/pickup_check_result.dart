sealed class PickupCheckResult {
  const PickupCheckResult();
}

class PickupDetails {
  const PickupDetails({
    required this.codeId,
    required this.childId,
    required this.childName,
    required this.collectorName,
    required this.validUntil,
    this.childOnThisPhone = true,
  });
  final String codeId;
  final String childId;

  /// Null when the child is not on this phone yet.
  final String? childName;
  final String collectorName;
  final DateTime validUntil; // UTC

  /// False when the child is not in this phone's register yet (not synced).
  /// The release is still recorded, and the teacher is told to sync.
  final bool childOnThisPhone;
}

class Valid extends PickupCheckResult {
  const Valid(this.details);
  final PickupDetails details;
}

enum RefusedReason {
  notSynced,
  invalidCode,
  expired,
  notYetValid,
  wrongCentre,
  cancelled,
  alreadyUsed,
  typedCode, // a typed code carries no signature, so it can't be checked
  cannotCheck, // no public key on this phone, or something went wrong
}

class Refused extends PickupCheckResult {
  const Refused(this.reason, {this.validFrom});
  final RefusedReason reason;

  /// When the code starts to work (UTC). Only set for [RefusedReason.notYetValid].
  final DateTime? validFrom;
}
