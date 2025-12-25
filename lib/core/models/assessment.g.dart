// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'assessment.dart';

MCQOption _$MCQOptionFromJson(Map<String, dynamic> json) => MCQOption(
      id: json['id'] as String,
      text: json['text'] as String,
      isCorrect: json['isCorrect'] as bool,
    );

Map<String, dynamic> _$MCQOptionToJson(MCQOption instance) => <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'isCorrect': instance.isCorrect,
    };

Assessment _$AssessmentFromJson(Map<String, dynamic> json) => Assessment(
      id: json['id'] as String,
      conceptId: json['conceptId'] as String,
      type: $enumDecode(_$AssessmentTypeEnumMap, json['type']),
      difficultyLevel: json['difficultyLevel'] as int,
      question: json['question'] as String,
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => MCQOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      correctAnswer: (json['correctAnswer'] as num?)?.toDouble(),
      tolerance: (json['tolerance'] as num?)?.toDouble(),
      hints: (json['hints'] as List<dynamic>).map((e) => e as String).toList(),
      intermediateSteps: json['intermediateSteps'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$AssessmentToJson(Assessment instance) => <String, dynamic>{
      'id': instance.id,
      'conceptId': instance.conceptId,
      'type': _$AssessmentTypeEnumMap[instance.type]!,
      'difficultyLevel': instance.difficultyLevel,
      'question': instance.question,
      'options': instance.options?.map((e) => e.toJson()).toList(),
      'correctAnswer': instance.correctAnswer,
      'tolerance': instance.tolerance,
      'hints': instance.hints,
      'intermediateSteps': instance.intermediateSteps,
    };

const _$AssessmentTypeEnumMap = {
  AssessmentType.mcq: 'mcq',
  AssessmentType.numerical: 'numerical',
};

T $enumDecode<T>(Map<T, Object> enumValues, Object source) {
  if (source == null) {
    throw ArgumentError('A value must be provided. Supported values: ${enumValues.values.join(', ')}');
  }
  return enumValues.entries.singleWhere((e) => e.value == source, orElse: () => enumValues.entries.first).key;
}

