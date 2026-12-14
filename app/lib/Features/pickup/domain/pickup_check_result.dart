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
  });
  final String codeId;
  final String childId;
  final String childName;
  final String collectorName;
  final DateTime validUntil; // UTC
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
  const Refused(this.reason);
  final RefusedReason reason;
}
