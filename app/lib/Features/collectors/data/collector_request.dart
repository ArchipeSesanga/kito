/// A parent asking me to be a trusted collector.
/// Matches CollectorRequestResponse in api/openapi/v1.json.
class CollectorRequest {
  const new({
    required this.id,
    required this.parentName,
    required this.createdAt,
    this.isBusy = false,
  });

  factory fromJson(Map<String, dynamic> json) {
    return CollectorRequest(
      id: json['id'] as String,
      parentName: json['parentName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
    );
  }

  final String id;
  final String parentName;
  final DateTime createdAt; // UTC

  /// True while accept or decline is being sent. Not part of the API.
  final bool isBusy;

  CollectorRequest copyWith({required bool isBusy}) {
    return CollectorRequest(
      id: id,
      parentName: parentName,
      createdAt: createdAt,
      isBusy: isBusy,
    );
  }
}
