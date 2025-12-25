import 'package:json_annotation/json_annotation.dart';

part 'progress.g.dart';

enum MasteryLevel {
  @JsonValue('not_started')
  notStarted,
  @JsonValue('learning')
  learning,
  @JsonValue('practicing')
  practicing,
  @JsonValue('mastered')
  mastered,
}

@JsonSerializable()
class Progress {
  final String studentId;
  final String conceptId;
  final int attempts;
  final MasteryLevel masteryLevel;
  final DateTime lastUpdated;
  final String? version; // For schema versioning

  Progress({
    required this.studentId,
    required this.conceptId,
    required this.attempts,
    required this.masteryLevel,
    required this.lastUpdated,
    this.version,
  });

  factory Progress.fromJson(Map<String, dynamic> json) => _$ProgressFromJson(json);
  Map<String, dynamic> toJson() => _$ProgressToJson(this);

  Progress copyWith({
    String? studentId,
    String? conceptId,
    int? attempts,
    MasteryLevel? masteryLevel,
    DateTime? lastUpdated,
    String? version,
  }) {
    return Progress(
      studentId: studentId ?? this.studentId,
      conceptId: conceptId ?? this.conceptId,
      attempts: attempts ?? this.attempts,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      version: version ?? this.version,
    );
  }
}

