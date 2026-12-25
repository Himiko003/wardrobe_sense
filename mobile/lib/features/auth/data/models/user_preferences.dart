class UserPreferences {
  const UserPreferences({
    this.preferredStyles = const <String>[],
    this.preferredColors = const <String>[],
    this.occasions = const <String>[],
    this.updatedAt,
  });

  final List<String> preferredStyles;
  final List<String> preferredColors;
  final List<String> occasions;
  final DateTime? updatedAt;

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      preferredStyles: (json['preferredStyles'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      preferredColors: (json['preferredColors'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      occasions: (json['occasions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'preferredStyles': preferredStyles,
    'preferredColors': preferredColors,
    'occasions': occasions,
  };
}
