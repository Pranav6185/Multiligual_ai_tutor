// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'concept.dart';

Concept _$ConceptFromJson(Map<String, dynamic> json) => Concept(
      id: json['id'] as String,
      chapterId: json['chapterId'] as String,
      prerequisites: (json['prerequisites'] as List<dynamic>).map((e) => e as String).toList(),
      difficultyLevel: json['difficultyLevel'] as int,
    );

Map<String, dynamic> _$ConceptToJson(Concept instance) => <String, dynamic>{
      'id': instance.id,
      'chapterId': instance.chapterId,
      'prerequisites': instance.prerequisites,
      'difficultyLevel': instance.difficultyLevel,
    };

