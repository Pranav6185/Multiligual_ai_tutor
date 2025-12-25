// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'progress.dart';

Progress _$ProgressFromJson(Map<String, dynamic> json) => Progress(
      studentId: json['studentId'] as String,
      conceptId: json['conceptId'] as String,
      attempts: json['attempts'] as int,
      masteryLevel: $enumDecode(_$MasteryLevelEnumMap, json['masteryLevel']),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      version: json['version'] as String?,
    );

Map<String, dynamic> _$ProgressToJson(Progress instance) => <String, dynamic>{
      'studentId': instance.studentId,
      'conceptId': instance.conceptId,
      'attempts': instance.attempts,
      'masteryLevel': _$MasteryLevelEnumMap[instance.masteryLevel]!,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
      'version': instance.version,
    };

const _$MasteryLevelEnumMap = {
  MasteryLevel.notStarted: 'not_started',
  MasteryLevel.learning: 'learning',
  MasteryLevel.practicing: 'practicing',
  MasteryLevel.mastered: 'mastered',
};

T $enumDecode<T>(Map<T, Object> enumValues, Object source) {
  if (source == null) {
    throw ArgumentError('A value must be provided. Supported values: ${enumValues.values.join(', ')}');
  }
  return enumValues.entries.singleWhere((e) => e.value == source, orElse: () => enumValues.entries.first).key;
}

