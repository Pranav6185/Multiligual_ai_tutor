class AppConfig {
  // Environment configuration
  static const String environment = String.fromEnvironment('ENV', defaultValue: 'dev');
  
  // Feature flags
  static const bool enableAdaptiveDifficulty = true;
  static const bool enablePrerequisiteRecommendations = true;
  static const bool enableLanguageSimplification = true;
  
  // Limits for low-end devices
  static const int maxRetryAttempts = 3;
  static const int maxHintCount = 2;
  static const int maxConceptsPerChapter = 50;
  
  // Mastery thresholds
  static const int attemptsForMastery = 5;
  static const double correctAnswerThreshold = 0.8; // 80% correct
  
  // Database
  static const String databaseName = 'multilingual_tutor.db';
  static const int databaseVersion = 1;
  
  // Supported languages
  static const List<String> supportedLanguages = ['hindi', 'english'];
  static const String defaultLanguage = 'english';
  static const String boardLanguage = 'english';
  
  // Supported subjects and grades
  static const List<String> supportedSubjects = ['mathematics', 'science', 'english'];
  static const List<int> supportedGrades = [8, 9];
}

