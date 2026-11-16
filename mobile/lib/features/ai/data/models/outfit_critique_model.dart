class OutfitCritiqueModel {
  const OutfitCritiqueModel({
    required this.overallScore,
    required this.critique,
    required this.strengths,
    required this.suggestions,
  });

  final int overallScore;
  final String critique;
  final List<String> strengths;
  final List<String> suggestions;

  factory OutfitCritiqueModel.fromJson(Map<String, dynamic> json) {
    return OutfitCritiqueModel(
      overallScore: (json['overallScore'] as num?)?.toInt() ?? 0,
      critique: json['critique'] as String? ?? '',
      strengths: (json['strengths'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      suggestions: (json['suggestions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
    );
  }

  Map<String, dynamic> toJson() => {
        'overallScore': overallScore,
        'critique': critique,
        'strengths': strengths,
        'suggestions': suggestions,
      };
}

