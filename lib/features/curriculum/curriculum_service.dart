import '../../core/storage/database_helper.dart';
import '../../core/models/chapter.dart';
import '../../core/models/concept.dart';
import '../../core/models/progress.dart';

class CurriculumService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // GET /chapters
  Future<List<Chapter>> getChapters({
    String? subject,
    int? grade,
  }) async {
    // Served from local cache (offline-first)
    return await _db.getChapters(subject: subject, grade: grade);
  }

  // Get concepts within a chapter
  Future<List<Concept>> getConceptsByChapter(String chapterId) async {
    return await _db.getConceptsByChapter(chapterId);
  }

  // Prerequisite graph traversal
  Future<List<Concept>> resolvePrerequisites(String conceptId) async {
    final concept = await _db.getConcept(conceptId);
    if (concept == null || !concept.hasPrerequisites()) {
      return [];
    }

    final prerequisites = <Concept>[];
    for (final prereqId in concept.prerequisites) {
      final prereq = await _db.getConcept(prereqId);
      if (prereq != null) {
        prerequisites.add(prereq);
        // Recursively resolve nested prerequisites
        prerequisites.addAll(await resolvePrerequisites(prereqId));
      }
    }

    return prerequisites;
  }

  // Check if student has mastered prerequisites
  Future<bool> hasPrerequisitesMastered(
    String studentId,
    String conceptId,
  ) async {
    final concept = await _db.getConcept(conceptId);
    if (concept == null || !concept.hasPrerequisites()) {
      return true;
    }

    for (final prereqId in concept.prerequisites) {
      final progress = await _db.getProgress(studentId, prereqId);
      if (progress == null ||
          progress.masteryLevel != MasteryLevel.mastered) {
        return false;
      }
    }

    return true;
  }
}

