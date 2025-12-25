import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import '../models/student.dart';
import '../models/chapter.dart';
import '../models/concept.dart';
import '../models/lesson.dart';
import '../models/assessment.dart';
import '../models/progress.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('multilingual_tutor.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      singleInstance: true, // Optimize for low-end devices
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Students table
    await db.execute('''
      CREATE TABLE students (
        id TEXT PRIMARY KEY,
        grade INTEGER NOT NULL,
        preferred_language TEXT NOT NULL,
        board_language TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Chapters table
    await db.execute('''
      CREATE TABLE chapters (
        id TEXT PRIMARY KEY,
        subject TEXT NOT NULL,
        grade INTEGER NOT NULL,
        title TEXT NOT NULL,
        data_version INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Concepts table
    await db.execute('''
      CREATE TABLE concepts (
        id TEXT PRIMARY KEY,
        chapter_id TEXT NOT NULL,
        prerequisites TEXT NOT NULL,
        difficulty_level INTEGER NOT NULL,
        FOREIGN KEY (chapter_id) REFERENCES chapters(id)
      )
    ''');

    // Lessons table (with language variants as JSON)
    await db.execute('''
      CREATE TABLE lessons (
        id TEXT PRIMARY KEY,
        concept_id TEXT NOT NULL,
        language_variants TEXT NOT NULL,
        FOREIGN KEY (concept_id) REFERENCES concepts(id)
      )
    ''');

    // Assessments table
    await db.execute('''
      CREATE TABLE assessments (
        id TEXT PRIMARY KEY,
        concept_id TEXT NOT NULL,
        type TEXT NOT NULL,
        difficulty_level INTEGER NOT NULL,
        question TEXT NOT NULL,
        options TEXT,
        correct_answer REAL,
        tolerance REAL,
        hints TEXT NOT NULL,
        intermediate_steps TEXT,
        FOREIGN KEY (concept_id) REFERENCES concepts(id)
      )
    ''');

    // Progress table (with atomic write support)
    await db.execute('''
      CREATE TABLE progress (
        student_id TEXT NOT NULL,
        concept_id TEXT NOT NULL,
        attempts INTEGER NOT NULL DEFAULT 0,
        mastery_level TEXT NOT NULL,
        last_updated INTEGER NOT NULL,
        version TEXT,
        checksum TEXT,
        PRIMARY KEY (student_id, concept_id)
      )
    ''');

    // Progress sync queue (for offline-first sync)
    await db.execute('''
      CREATE TABLE progress_sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT NOT NULL,
        concept_id TEXT NOT NULL,
        progress_data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create indexes for performance on low-end devices
    await db.execute('CREATE INDEX idx_chapters_grade_subject ON chapters(grade, subject)');
    await db.execute('CREATE INDEX idx_concepts_chapter ON concepts(chapter_id)');
    await db.execute('CREATE INDEX idx_progress_student ON progress(student_id)');
    await db.execute('CREATE INDEX idx_sync_queue_unsynced ON progress_sync_queue(synced, created_at)');
  }

  // Atomic write helper
  Future<void> atomicWrite(Future<void> Function(Database db) writeOperation) async {
    final db = await database;
    final batch = db.batch();
    
    try {
      await db.transaction((txn) async {
        await writeOperation(txn);
      });
    } catch (e) {
      // Rollback is automatic in transaction
      rethrow;
    }
  }

  // Student operations
  Future<void> insertStudent(Student student) async {
    final db = await database;
    await db.insert(
      'students',
      {
        'id': student.id,
        'grade': student.grade,
        'preferred_language': student.preferredLanguage,
        'board_language': student.boardLanguage,
        'created_at': DateTime.now().millisecondsSinceEpoch,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Student?> getStudent(String id) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    return Student(
      id: map['id'] as String,
      grade: map['grade'] as int,
      preferredLanguage: map['preferred_language'] as String,
      boardLanguage: map['board_language'] as String,
    );
  }

  // Chapter operations
  Future<void> insertChapter(Chapter chapter) async {
    final db = await database;
    await db.insert(
      'chapters',
      {
        'id': chapter.id,
        'subject': chapter.subject,
        'grade': chapter.grade,
        'title': chapter.title,
        'data_version': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Chapter>> getChapters({String? subject, int? grade}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;

    if (subject != null && grade != null) {
      where = 'subject = ? AND grade = ?';
      whereArgs = [subject, grade];
    } else if (subject != null) {
      where = 'subject = ?';
      whereArgs = [subject];
    } else if (grade != null) {
      where = 'grade = ?';
      whereArgs = [grade];
    }

    final maps = await db.query(
      'chapters',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'title ASC',
    );

    return maps.map((map) => Chapter(
      id: map['id'] as String,
      subject: map['subject'] as String,
      grade: map['grade'] as int,
      title: map['title'] as String,
    )).toList();
  }

  // Concept operations
  Future<void> insertConcept(Concept concept) async {
    final db = await database;
    await db.insert(
      'concepts',
      {
        'id': concept.id,
        'chapter_id': concept.chapterId,
        'prerequisites': jsonEncode(concept.prerequisites),
        'difficulty_level': concept.difficultyLevel,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Concept>> getConceptsByChapter(String chapterId) async {
    final db = await database;
    final maps = await db.query(
      'concepts',
      where: 'chapter_id = ?',
      whereArgs: [chapterId],
      orderBy: 'difficulty_level ASC',
    );

    return maps.map((map) {
      final prereqsJson = map['prerequisites'] as String;
      return Concept(
        id: map['id'] as String,
        chapterId: map['chapter_id'] as String,
        prerequisites: List<String>.from(jsonDecode(prereqsJson)),
        difficultyLevel: map['difficulty_level'] as int,
      );
    }).toList();
  }

  Future<Concept?> getConcept(String id) async {
    final db = await database;
    final maps = await db.query(
      'concepts',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    final prereqsJson = map['prerequisites'] as String;
    return Concept(
      id: map['id'] as String,
      chapterId: map['chapter_id'] as String,
      prerequisites: List<String>.from(jsonDecode(prereqsJson)),
      difficultyLevel: map['difficulty_level'] as int,
    );
  }

  // Lesson operations
  Future<void> insertLesson(Lesson lesson) async {
    final db = await database;
    await db.insert(
      'lessons',
      {
        'id': lesson.id,
        'concept_id': lesson.conceptId,
        'language_variants': jsonEncode(lesson.languageVariants.map((v) => v.toJson()).toList()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Lesson?> getLessonByConcept(String conceptId) async {
    final db = await database;
    final maps = await db.query(
      'lessons',
      where: 'concept_id = ?',
      whereArgs: [conceptId],
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    final variantsJson = map['language_variants'] as String;
    final variants = (jsonDecode(variantsJson) as List)
        .map((v) => LanguageVariant.fromJson(v as Map<String, dynamic>))
        .toList();

    return Lesson(
      id: map['id'] as String,
      conceptId: map['concept_id'] as String,
      languageVariants: variants,
    );
  }

  // Assessment operations
  Future<void> insertAssessment(Assessment assessment) async {
    final db = await database;
    await db.insert(
      'assessments',
      {
        'id': assessment.id,
        'concept_id': assessment.conceptId,
        'type': assessment.type.name,
        'difficulty_level': assessment.difficultyLevel,
        'question': assessment.question,
        'options': assessment.options != null ? jsonEncode(assessment.options!.map((o) => o.toJson()).toList()) : null,
        'correct_answer': assessment.correctAnswer,
        'tolerance': assessment.tolerance,
        'hints': jsonEncode(assessment.hints),
        'intermediate_steps': assessment.intermediateSteps != null ? jsonEncode(assessment.intermediateSteps) : null,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Assessment>> getAssessmentsByConcept(String conceptId, {int? difficultyLevel}) async {
    final db = await database;
    String? where = 'concept_id = ?';
    List<dynamic>? whereArgs = [conceptId];

    if (difficultyLevel != null) {
      where += ' AND difficulty_level = ?';
      whereArgs!.add(difficultyLevel);
    }

    final maps = await db.query(
      'assessments',
      where: where,
      whereArgs: whereArgs,
    );

    return maps.map((map) {
      final type = AssessmentType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AssessmentType.mcq,
      );

      List<MCQOption>? options;
      if (map['options'] != null) {
        final optionsJson = map['options'] as String;
        options = (jsonDecode(optionsJson) as List)
            .map((o) => MCQOption.fromJson(o as Map<String, dynamic>))
            .toList();
      }

      final hintsJson = map['hints'] as String;
      final hints = List<String>.from(jsonDecode(hintsJson));

      Map<String, dynamic>? intermediateSteps;
      if (map['intermediate_steps'] != null) {
        intermediateSteps = jsonDecode(map['intermediate_steps'] as String) as Map<String, dynamic>;
      }

      return Assessment(
        id: map['id'] as String,
        conceptId: map['concept_id'] as String,
        type: type,
        difficultyLevel: map['difficulty_level'] as int,
        question: map['question'] as String,
        options: options,
        correctAnswer: map['correct_answer'] != null ? (map['correct_answer'] as num).toDouble() : null,
        tolerance: map['tolerance'] != null ? (map['tolerance'] as num).toDouble() : null,
        hints: hints,
        intermediateSteps: intermediateSteps,
      );
    }).toList();
  }

  // Progress operations (with atomic writes and checksum)
  Future<void> saveProgress(Progress progress) async {
    final db = await database;
    final progressJson = jsonEncode(progress.toJson());
    final checksum = _calculateChecksum(progressJson);

    await atomicWrite((txn) async {
      await txn.insert(
        'progress',
        {
          'student_id': progress.studentId,
          'concept_id': progress.conceptId,
          'attempts': progress.attempts,
          'mastery_level': progress.masteryLevel.name,
          'last_updated': progress.lastUpdated.millisecondsSinceEpoch,
          'version': progress.version ?? '1.0',
          'checksum': checksum,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Add to sync queue
      await txn.insert(
        'progress_sync_queue',
        {
          'student_id': progress.studentId,
          'concept_id': progress.conceptId,
          'progress_data': progressJson,
          'created_at': DateTime.now().millisecondsSinceEpoch,
          'synced': 0,
        },
      );
    });
  }

  Future<Progress?> getProgress(String studentId, String conceptId) async {
    final db = await database;
    final maps = await db.query(
      'progress',
      where: 'student_id = ? AND concept_id = ?',
      whereArgs: [studentId, conceptId],
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    final progressJson = jsonEncode({
      'studentId': map['student_id'],
      'conceptId': map['concept_id'],
      'attempts': map['attempts'],
      'masteryLevel': map['mastery_level'],
      'lastUpdated': map['last_updated'],
      'version': map['version'],
    });

    // Verify checksum
    final storedChecksum = map['checksum'] as String?;
    final calculatedChecksum = _calculateChecksum(progressJson);
    if (storedChecksum != null && storedChecksum != calculatedChecksum) {
      // Data corruption detected
      throw Exception('Progress data corruption detected for $studentId/$conceptId');
    }

    return Progress(
      studentId: map['student_id'] as String,
      conceptId: map['concept_id'] as String,
      attempts: map['attempts'] as int,
      masteryLevel: MasteryLevel.values.firstWhere(
        (e) => e.name == map['mastery_level'],
        orElse: () => MasteryLevel.notStarted,
      ),
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(map['last_updated'] as int),
      version: map['version'] as String?,
    );
  }

  Future<List<Progress>> getAllProgress(String studentId) async {
    final db = await database;
    final maps = await db.query(
      'progress',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );

    return maps.map((map) {
      return Progress(
        studentId: map['student_id'] as String,
        conceptId: map['concept_id'] as String,
        attempts: map['attempts'] as int,
        masteryLevel: MasteryLevel.values.firstWhere(
          (e) => e.name == map['mastery_level'],
          orElse: () => MasteryLevel.notStarted,
        ),
        lastUpdated: DateTime.fromMillisecondsSinceEpoch(map['last_updated'] as int),
        version: map['version'] as String?,
      );
    }).toList();
  }

  String _calculateChecksum(String data) {
    // Simple checksum for corruption detection
    return data.hashCode.toString();
  }

  // Sync queue operations
  Future<List<Map<String, dynamic>>> getUnsyncedProgress() async {
    final db = await database;
    return await db.query(
      'progress_sync_queue',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markProgressSynced(int queueId) async {
    final db = await database;
    await db.update(
      'progress_sync_queue',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [queueId],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

