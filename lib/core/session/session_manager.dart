import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../models/progress.dart';
import '../storage/database_helper.dart';

enum SessionState {
  idle,
  starting,
  active,
  ending,
  ended,
}

class SessionManager extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  
  SessionState _state = SessionState.idle;
  Student? _currentStudent;
  DateTime? _sessionStartTime;
  DateTime? _sessionEndTime;

  SessionState get state => _state;
  Student? get currentStudent => _currentStudent;
  DateTime? get sessionStartTime => _sessionStartTime;
  bool get isActive => _state == SessionState.active;

  // POST /session/start
  Future<Map<String, dynamic>> startSession(String studentId) async {
    if (_state != SessionState.idle && _state != SessionState.ended) {
      throw Exception('Cannot start session: current state is $_state');
    }

    _state = SessionState.starting;
    notifyListeners();

    try {
      // Load student from local storage
      final student = await _db.getStudent(studentId);
      if (student == null) {
        throw Exception('Student not found: $studentId');
      }

      _currentStudent = student;

      // Load last consistent offline progress
      final allProgress = await _db.getAllProgress(studentId);
      
      // Determine resume point (last concept with progress)
      String? resumeConceptId;
      Progress? lastProgress;
      if (allProgress.isNotEmpty) {
        allProgress.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
        lastProgress = allProgress.first;
        resumeConceptId = lastProgress.conceptId;
      }

      _sessionStartTime = DateTime.now();
      _state = SessionState.active;
      notifyListeners();

      return {
        'student': student,
        'resumePoint': resumeConceptId,
        'lastProgress': lastProgress?.toJson(),
        'totalConceptsLearned': allProgress.length,
      };
    } catch (e) {
      _state = SessionState.idle;
      notifyListeners();
      rethrow;
    }
  }

  // POST /session/end
  Future<void> endSession() async {
    if (_state != SessionState.active) {
      throw Exception('Cannot end session: current state is $_state');
    }

    _state = SessionState.ending;
    notifyListeners();

    try {
      // Force flush all pending progress (atomic writes already handled in saveProgress)
      // This is a no-op if using atomic writes, but ensures consistency
      if (_currentStudent != null) {
        // Any pending progress saves are already queued
        // This is where we'd trigger a final sync attempt if online
      }

      _sessionEndTime = DateTime.now();
      _state = SessionState.ended;
      notifyListeners();
    } catch (e) {
      // Even if flush fails, mark session as ended
      _state = SessionState.ended;
      notifyListeners();
      rethrow;
    }
  }

  void reset() {
    _state = SessionState.idle;
    _currentStudent = null;
    _sessionStartTime = null;
    _sessionEndTime = null;
    notifyListeners();
  }
}

