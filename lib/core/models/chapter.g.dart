// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'chapter.dart';

Chapter _$ChapterFromJson(Map<String, dynamic> json) => Chapter(
      id: json['id'] as String,
      subject: json['subject'] as String,
      grade: json['grade'] as int,
      title: json['title'] as String,
    );

Map<String, dynamic> _$ChapterToJson(Chapter instance) => <String, dynamic>{
      'id': instance.id,
      'subject': instance.subject,
      'grade': instance.grade,
      'title': instance.title,
    };

