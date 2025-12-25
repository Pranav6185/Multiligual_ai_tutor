import 'package:json_annotation/json_annotation.dart';

part 'assessment.g.dart';

enum AssessmentType {
  @JsonValue('mcq')
  mcq,
  @JsonValue('numerical')
  numerical,
}

@JsonSerializable()
class MCQOption {
  final String id;
  final String text;
  final bool isCorrect;

  MCQOption({
    required this.id,
    required this.text,
    required this.isCorrect,
  });

  factory MCQOption.fromJson(Map<String, dynamic> json) => _$MCQOptionFromJson(json);
  Map<String, dynamic> toJson() => _$MCQOptionToJson(this);
}

@JsonSerializable()
class Assessment {
  final String id;
  final String conceptId;
  final AssessmentType type;
  final int difficultyLevel;
  final String question;
  final List<MCQOption>? options; // For MCQ type
  final double? correctAnswer; // For numerical type
  final double? tolerance; // For numerical tolerance
  final List<String> hints; // Pre-bundled hints
  final Map<String, dynamic>? intermediateSteps; // For Maths evaluation

  Assessment({
    required this.id,
    required this.conceptId,
    required this.type,
    required this.difficultyLevel,
    required this.question,
    this.options,
    this.correctAnswer,
    this.tolerance,
    required this.hints,
    this.intermediateSteps,
  });

  factory Assessment.fromJson(Map<String, dynamic> json) => _$AssessmentFromJson(json);
  Map<String, dynamic> toJson() => _$AssessmentToJson(this);

  bool isValid() {
    if (type == AssessmentType.mcq) {
      return options != null && options!.isNotEmpty && options!.any((o) => o.isCorrect);
    } else {
      return correctAnswer != null;
    }
  }
}

