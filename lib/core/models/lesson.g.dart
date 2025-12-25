// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'lesson.dart';

LanguageVariant _$LanguageVariantFromJson(Map<String, dynamic> json) => LanguageVariant(
      language: json['language'] as String,
      explanation: json['explanation'] as String,
      simplifiedExplanation: json['simplifiedExplanation'] as String?,
    );

Map<String, dynamic> _$LanguageVariantToJson(LanguageVariant instance) => <String, dynamic>{
      'language': instance.language,
      'explanation': instance.explanation,
      'simplifiedExplanation': instance.simplifiedExplanation,
    };

Lesson _$LessonFromJson(Map<String, dynamic> json) => Lesson(
      id: json['id'] as String,
      conceptId: json['conceptId'] as String,
      languageVariants: (json['languageVariants'] as List<dynamic>)
          .map((e) => LanguageVariant.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LessonToJson(Lesson instance) => <String, dynamic>{
      'id': instance.id,
      'conceptId': instance.conceptId,
      'languageVariants': instance.languageVariants.map((e) => e.toJson()).toList(),
    };

