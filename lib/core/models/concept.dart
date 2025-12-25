import 'package:json_annotation/json_annotation.dart';

part 'concept.g.dart';

@JsonSerializable()
class Concept {
  final String id;
  final String chapterId;
  final List<String> prerequisites; // List of concept IDs
  final int difficultyLevel; // 1-5 scale

  Concept({
    required this.id,
    required this.chapterId,
    required this.prerequisites,
    required this.difficultyLevel,
  });

  factory Concept.fromJson(Map<String, dynamic> json) => _$ConceptFromJson(json);
  Map<String, dynamic> toJson() => _$ConceptToJson(this);

  bool hasPrerequisites() => prerequisites.isNotEmpty;
}

