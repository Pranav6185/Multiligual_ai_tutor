import 'package:json_annotation/json_annotation.dart';

part 'student.g.dart';

@JsonSerializable()
class Student {
  final String id;
  final int grade;
  final String preferredLanguage; // 'hindi' or 'english'
  final String boardLanguage; // Always 'english' for board exams

  Student({
    required this.id,
    required this.grade,
    required this.preferredLanguage,
    required this.boardLanguage,
  });

  factory Student.fromJson(Map<String, dynamic> json) => _$StudentFromJson(json);
  Map<String, dynamic> toJson() => _$StudentToJson(this);

  Student copyWith({
    String? id,
    int? grade,
    String? preferredLanguage,
    String? boardLanguage,
  }) {
    return Student(
      id: id ?? this.id,
      grade: grade ?? this.grade,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      boardLanguage: boardLanguage ?? this.boardLanguage,
    );
  }
}

