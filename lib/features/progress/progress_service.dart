import '../../core/storage/database_helper.dart';
import '../../core/models/progress.dart';

class ProgressService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // POST /progress/save
  Future<void> saveProgress(Progress progress) async {
    // Atomic write with idempotency (handled by database layer)
    await _db.saveProgress(progress);
  }

  // Get all progress for a student
  Future<List<Progress>> getStudentProgress(String studentId) async {
    return await _db.getAllProgress(studentId);
  }

  // Get progress for a specific concept
  Future<Progress?> getConceptProgress(String studentId, String conceptId) async {
    return await _db.getProgress(studentId, conceptId);
  }
}

