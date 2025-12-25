import '../../core/storage/database_helper.dart';
import '../../core/models/lesson.dart';
import '../../core/models/concept.dart';
import '../../core/models/student.dart';
import '../curriculum/curriculum_service.dart';

class LessonPayload {
  final Lesson lesson;
  final bool hasPrerequisites;
  final List<String>? missingPrerequisites;

  LessonPayload({
    required this.lesson,
    required this.hasPrerequisites,
    this.missingPrerequisites,
  });
}

class LessonService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final CurriculumService _curriculumService = CurriculumService();

  // GET /lessons/load
  Future<LessonPayload> loadLesson(
    String conceptId,
    Student student,
  ) async {
    // Offline-only lesson loading
    final lesson = await _db.getLessonByConcept(conceptId);
    if (lesson == null) {
      throw Exception('Lesson not found for concept: $conceptId');
    }

    // Check prerequisites
    final concept = await _db.getConcept(conceptId);
    final hasPrerequisites = concept?.hasPrerequisites() ?? false;
    
    List<String>? missingPrerequisites;
    if (hasPrerequisites) {
      final mastered = await _curriculumService.hasPrerequisitesMastered(
        student.id,
        conceptId,
      );
      if (!mastered) {
        missingPrerequisites = concept!.prerequisites;
      }
    }

    return LessonPayload(
      lesson: lesson,
      hasPrerequisites: hasPrerequisites,
      missingPrerequisites: missingPrerequisites,
    );
  }

  // Get lesson variant based on student's preferred language
  LanguageVariant getLessonVariant(Lesson lesson, Student student) {
    final variant = lesson.getVariant(student.preferredLanguage);
    if (variant == null) {
      throw Exception('No language variant found for ${student.preferredLanguage}');
    }
    return variant;
  }

  // Get simplified explanation if available
  LanguageVariant? getSimplifiedVariant(Lesson lesson, String language) {
    final variant = lesson.getVariant(language);
    if (variant?.simplifiedExplanation != null) {
      return LanguageVariant(
        language: variant!.language,
        explanation: variant.simplifiedExplanation!,
      );
    }
    return variant;
  }
}

