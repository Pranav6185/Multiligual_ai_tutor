import 'package:json_annotation/json_annotation.dart';

part 'chapter.g.dart';

@JsonSerializable()
class Chapter {
  final String id;
  final String subject; // 'mathematics', 'science', 'english'
  final int grade;
  final String title;

  Chapter({
    required this.id,
    required this.subject,
    required this.grade,
    required this.title,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) => _$ChapterFromJson(json);
  Map<String, dynamic> toJson() => _$ChapterToJson(this);
}

