class ScanHistory {
  final String id;
  final String type;
  final String value;
  final DateTime createdAt;

  ScanHistory({
    required this.id,
    required this.type,
    required this.value,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'value': value,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ScanHistory.fromJson(Map<String, dynamic> json) {
    return ScanHistory(
      id: json['id'] as String,
      type: json['type'] as String,
      value: json['value'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
