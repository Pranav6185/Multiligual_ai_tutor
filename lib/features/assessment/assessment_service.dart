import '../../core/storage/database_helper.dart';
import '../../core/models/assessment.dart';
import '../../core/models/progress.dart';
import '../../core/models/student.dart';
import '../../core/config/app_config.dart';
import '../progress/progress_service.dart';

enum AssessmentResult {
  correct,
  incorrect,
  partial, // For intermediate steps in Maths
}

class AssessmentAttempt {
  final Assessment assessment;
  final int retryCount;
  final int hintCount;
  final DateTime startTime;

  AssessmentAttempt({
    required this.assessment,
    required this.retryCount,
    required this.hintCount,
    required this.startTime,
  });
}

class AssessmentEvaluation {
  final AssessmentResult result;
  final String? feedback;
  final bool canRetry;
  final bool canGetHint;
  final MasteryLevel? newMasteryLevel;
  final int? suggestedDifficultyLevel;

  AssessmentEvaluation({
    required this.result,
    this.feedback,
    required this.canRetry,
    required this.canGetHint,
    this.newMasteryLevel,
    this.suggestedDifficultyLevel,
  });
}

class AssessmentService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final ProgressService _progressService = ProgressService();

  // POST /assessment/start
  Future<AssessmentAttempt> startAssessment(
    String conceptId,
    Student student,
  ) async {
    // Get student's current progress to determine difficulty
    final progress = await _db.getProgress(student.id, conceptId);
    final masteryLevel = progress?.masteryLevel ?? MasteryLevel.notStarted;

    // Select difficulty based on mastery
    int difficultyLevel = _getDifficultyForMastery(masteryLevel);

    // Get assessment for this concept and difficulty
    final assessments = await _db.getAssessmentsByConcept(
      conceptId,
      difficultyLevel: difficultyLevel,
    );

    if (assessments.isEmpty) {
      // Fallback to any available assessment
      final allAssessments = await _db.getAssessmentsByConcept(conceptId);
      if (allAssessments.isEmpty) {
        throw Exception('No assessment found for concept: $conceptId');
      }
      return AssessmentAttempt(
        assessment: allAssessments.first,
        retryCount: 0,
        hintCount: 0,
        startTime: DateTime.now(),
      );
    }

    return AssessmentAttempt(
      assessment: assessments.first,
      retryCount: 0,
      hintCount: 0,
      startTime: DateTime.now(),
    );
  }

  // POST /assessment/submit
  Future<AssessmentEvaluation> submitAnswer(
    Assessment assessment,
    dynamic studentAnswer,
    Student student,
    int retryCount,
    int hintCount,
  ) async {
    final canRetry = retryCount < AppConfig.maxRetryAttempts;
    final canGetHint = hintCount < AppConfig.maxHintCount;

    AssessmentResult result;
    String? feedback;

    if (assessment.type == AssessmentType.mcq) {
      result = _evaluateMCQ(assessment, studentAnswer);
      feedback = result == AssessmentResult.correct
          ? 'सही उत्तर! (Correct answer!)'
          : 'गलत उत्तर। कृपया पुनः प्रयास करें। (Incorrect. Please try again.)';
    } else {
      result = _evaluateNumerical(assessment, studentAnswer);
      feedback = result == AssessmentResult.correct
          ? 'सही उत्तर! (Correct answer!)'
          : 'गलत उत्तर। कृपया पुनः प्रयास करें। (Incorrect. Please try again.)';
    }

    // Update progress based on result
    final progress = await _db.getProgress(student.id, assessment.conceptId);
    final newProgress = _updateProgressAfterAssessment(
      progress,
      assessment.conceptId,
      student.id,
      result,
    );

    await _progressService.saveProgress(newProgress);

    // Determine new mastery level and difficulty suggestion
    MasteryLevel? newMasteryLevel = newProgress.masteryLevel;
    int? suggestedDifficulty = _suggestDifficulty(
      newProgress.masteryLevel,
      result,
      assessment.difficultyLevel,
    );

    return AssessmentEvaluation(
      result: result,
      feedback: feedback,
      canRetry: canRetry && result != AssessmentResult.correct,
      canGetHint: canGetHint && result != AssessmentResult.correct,
      newMasteryLevel: newMasteryLevel,
      suggestedDifficultyLevel: suggestedDifficulty,
    );
  }

  // POST /assessment/hint
  Future<String> getHint(Assessment assessment, int hintCount) async {
    if (hintCount >= assessment.hints.length) {
      return 'कोई और संकेत उपलब्ध नहीं है। (No more hints available.)';
    }

    return assessment.hints[hintCount];
  }

  AssessmentResult _evaluateMCQ(Assessment assessment, dynamic answer) {
    if (assessment.options == null) {
      return AssessmentResult.incorrect;
    }

    // Answer can be option ID or index
    String? selectedOptionId;
    if (answer is String) {
      selectedOptionId = answer;
    } else if (answer is int && answer < assessment.options!.length) {
      selectedOptionId = assessment.options![answer].id;
    }

    if (selectedOptionId == null) {
      return AssessmentResult.incorrect;
    }

    final selectedOption = assessment.options!.firstWhere(
      (opt) => opt.id == selectedOptionId,
      orElse: () => assessment.options!.first,
    );

    return selectedOption.isCorrect
        ? AssessmentResult.correct
        : AssessmentResult.incorrect;
  }

  AssessmentResult _evaluateNumerical(Assessment assessment, dynamic answer) {
    if (assessment.correctAnswer == null) {
      return AssessmentResult.incorrect;
    }

    double? numericAnswer;
    if (answer is double) {
      numericAnswer = answer;
    } else if (answer is int) {
      numericAnswer = answer.toDouble();
    } else if (answer is String) {
      numericAnswer = double.tryParse(answer);
    }

    if (numericAnswer == null) {
      return AssessmentResult.incorrect;
    }

    final tolerance = assessment.tolerance ?? 0.01;
    final difference = (numericAnswer - assessment.correctAnswer!).abs();

    return difference <= tolerance
        ? AssessmentResult.correct
        : AssessmentResult.incorrect;
  }

  Progress _updateProgressAfterAssessment(
    Progress? existingProgress,
    String conceptId,
    String studentId,
    AssessmentResult result,
  ) {
    final attempts = (existingProgress?.attempts ?? 0) + 1;
    MasteryLevel masteryLevel = existingProgress?.masteryLevel ?? MasteryLevel.notStarted;

    // Update mastery based on attempts and correctness
    if (result == AssessmentResult.correct) {
      if (masteryLevel == MasteryLevel.notStarted) {
        masteryLevel = MasteryLevel.learning;
      } else if (attempts >= AppConfig.attemptsForMastery) {
        masteryLevel = MasteryLevel.mastered;
      } else if (attempts >= 3) {
        masteryLevel = MasteryLevel.practicing;
      }
    }

    return Progress(
      studentId: studentId,
      conceptId: conceptId,
      attempts: attempts,
      masteryLevel: masteryLevel,
      lastUpdated: DateTime.now(),
      version: '1.0',
    );
  }

  int _getDifficultyForMastery(MasteryLevel mastery) {
    switch (mastery) {
      case MasteryLevel.notStarted:
      case MasteryLevel.learning:
        return 1;
      case MasteryLevel.practicing:
        return 2;
      case MasteryLevel.mastered:
        return 3;
    }
  }

  int? _suggestDifficulty(
    MasteryLevel mastery,
    AssessmentResult result,
    int currentDifficulty,
  ) {
    if (!AppConfig.enableAdaptiveDifficulty) {
      return null;
    }

    // Adaptive difficulty adjustment
    if (result == AssessmentResult.correct && mastery == MasteryLevel.mastered) {
      // Increase difficulty if mastered
      return currentDifficulty < 5 ? currentDifficulty + 1 : null;
    } else if (result == AssessmentResult.incorrect && currentDifficulty > 1) {
      // Decrease difficulty if struggling
      return currentDifficulty - 1;
    }

    return null;
  }
}

