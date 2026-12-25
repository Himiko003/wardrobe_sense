class SessionInfo {
  const SessionInfo({
    required this.id,
    required this.expiresAt,
    required this.createdAt,
    required this.isCurrent,
    this.userAgent,
    this.lastSeenAt,
  });

  final String id;
  final String? userAgent;
  final DateTime? lastSeenAt;
  final DateTime expiresAt;
  final DateTime createdAt;
  final bool isCurrent;

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    return SessionInfo(
      id: json['id'] as String,
      userAgent: json['userAgent'] as String?,
      lastSeenAt: json['lastSeenAt'] != null
          ? DateTime.tryParse(json['lastSeenAt'] as String)
          : null,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isCurrent: json['isCurrent'] as bool? ?? false,
    );
  }
}
