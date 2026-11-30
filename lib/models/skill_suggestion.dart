class SkillSuggestion {
  final int id;
  final String canonicalName;
  final String category;
  final int usageCount;
  final String? matchedAlias;
  final String matchType;

  const SkillSuggestion({
    required this.id,
    required this.canonicalName,
    required this.category,
    required this.usageCount,
    this.matchedAlias,
    required this.matchType,
  });

  factory SkillSuggestion.fromJson(Map<String, dynamic> json) {
    return SkillSuggestion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      canonicalName: json['canonicalName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'GENERAL',
      usageCount: (json['usageCount'] as num?)?.toInt() ?? 0,
      matchedAlias: json['matchedAlias']?.toString(),
      matchType: json['matchType']?.toString() ?? '',
    );
  }
}

class ResolvedSkill {
  final String input;
  final int id;
  final String canonicalName;
  final String category;
  final String? matchedAlias;
  final bool createdNew;
  final String resolutionType;

  const ResolvedSkill({
    required this.input,
    required this.id,
    required this.canonicalName,
    required this.category,
    this.matchedAlias,
    required this.createdNew,
    required this.resolutionType,
  });

  factory ResolvedSkill.fromJson(Map<String, dynamic> json) {
    return ResolvedSkill(
      input: json['input']?.toString() ?? '',
      id: (json['id'] as num?)?.toInt() ?? 0,
      canonicalName: json['canonicalName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'GENERAL',
      matchedAlias: json['matchedAlias']?.toString(),
      createdNew: json['createdNew'] == true,
      resolutionType: json['resolutionType']?.toString() ?? '',
    );
  }
}
