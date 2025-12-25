import 'package:json_annotation/json_annotation.dart';

part 'lesson.g.dart';

@JsonSerializable()
class LanguageVariant {
  final String language; // 'hindi' or 'english'
  final String explanation;
  final String? simplifiedExplanation; // For language simplification

  LanguageVariant({
    required this.language,
    required this.explanation,
    this.simplifiedExplanation,
  });

  factory LanguageVariant.fromJson(Map<String, dynamic> json) => _$LanguageVariantFromJson(json);
  Map<String, dynamic> toJson() => _$LanguageVariantToJson(this);
}

@JsonSerializable()
class Lesson {
  final String id;
  final String conceptId;
  final List<LanguageVariant> languageVariants;

  Lesson({
    required this.id,
    required this.conceptId,
    required this.languageVariants,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) => _$LessonFromJson(json);
  Map<String, dynamic> toJson() => _$LessonToJson(this);

  LanguageVariant? getVariant(String language) {
    try {
      return languageVariants.firstWhere((v) => v.language == language);
    } catch (e) {
      // Fallback to English if preferred language not found
      return languageVariants.firstWhere(
        (v) => v.language == 'english',
        orElse: () => languageVariants.first,
      );
    }
  }
}

