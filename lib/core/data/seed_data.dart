// Data seeding utility for initial app setup
// This populates the database with sample curriculum data

import '../storage/database_helper.dart';
import '../models/chapter.dart';
import '../models/concept.dart';
import '../models/lesson.dart';
import '../models/assessment.dart' as assessment_models;
import 'package:uuid/uuid.dart';

class SeedData {
  static final DatabaseHelper _db = DatabaseHelper.instance;
  static const _uuid = Uuid();

  static Future<void> seedInitialData() async {
    // Seed sample chapters
    await _seedChapters();
    
    // Seed sample concepts
    await _seedConcepts();
    
    // Seed sample lessons
    await _seedLessons();
    
    // Seed sample assessments
    await _seedAssessments();
  }

  static Future<void> _seedChapters() async {
    final chapters = [
      // Mathematics Grade 8
      Chapter(
        id: 'math_8_1',
        subject: 'mathematics',
        grade: 8,
        title: 'Rational Numbers',
      ),
      Chapter(
        id: 'math_8_2',
        subject: 'mathematics',
        grade: 8,
        title: 'Linear Equations in One Variable',
      ),
      // Science Grade 8
      Chapter(
        id: 'sci_8_1',
        subject: 'science',
        grade: 8,
        title: 'Crop Production and Management',
      ),
      Chapter(
        id: 'sci_8_2',
        subject: 'science',
        grade: 8,
        title: 'Microorganisms: Friend and Foe',
      ),
      // English Grade 8
      Chapter(
        id: 'eng_8_1',
        subject: 'english',
        grade: 8,
        title: 'The Best Christmas Present in the World',
      ),
    ];

    for (final chapter in chapters) {
      await _db.insertChapter(chapter);
    }
  }

  static Future<void> _seedConcepts() async {
    final concepts = [
      // Rational Numbers concepts
      Concept(
        id: 'concept_math_8_1_1',
        chapterId: 'math_8_1',
        prerequisites: [],
        difficultyLevel: 1,
      ),
      Concept(
        id: 'concept_math_8_1_2',
        chapterId: 'math_8_1',
        prerequisites: ['concept_math_8_1_1'],
        difficultyLevel: 2,
      ),
      // Linear Equations concepts
      Concept(
        id: 'concept_math_8_2_1',
        chapterId: 'math_8_2',
        prerequisites: [],
        difficultyLevel: 1,
      ),
      // Science concepts
      Concept(
        id: 'concept_sci_8_1_1',
        chapterId: 'sci_8_1',
        prerequisites: [],
        difficultyLevel: 1,
      ),
      // English concepts
      Concept(
        id: 'concept_eng_8_1_1',
        chapterId: 'eng_8_1',
        prerequisites: [],
        difficultyLevel: 1,
      ),
    ];

    for (final concept in concepts) {
      await _db.insertConcept(concept);
    }
  }

  static Future<void> _seedLessons() async {
    final lessons = [
      Lesson(
        id: 'lesson_math_8_1_1',
        conceptId: 'concept_math_8_1_1',
        languageVariants: [
          LanguageVariant(
            language: 'hindi',
            explanation: 'परिमेय संख्याएँ वे संख्याएँ हैं जिन्हें p/q के रूप में व्यक्त किया जा सकता है, जहाँ p और q पूर्णांक हैं और q ≠ 0 है।',
            simplifiedExplanation: 'परिमेय संख्या = भिन्न (जैसे 1/2, 3/4)',
          ),
          LanguageVariant(
            language: 'english',
            explanation: 'Rational numbers are numbers that can be expressed in the form p/q, where p and q are integers and q ≠ 0.',
            simplifiedExplanation: 'Rational number = fraction (like 1/2, 3/4)',
          ),
        ],
      ),
      Lesson(
        id: 'lesson_math_8_2_1',
        conceptId: 'concept_math_8_2_1',
        languageVariants: [
          LanguageVariant(
            language: 'hindi',
            explanation: 'एक चर में रैखिक समीकरण वह समीकरण है जिसमें चर की घात 1 होती है। उदाहरण: 2x + 3 = 7',
            simplifiedExplanation: 'रैखिक समीकरण = एक अज्ञात संख्या वाला समीकरण',
          ),
          LanguageVariant(
            language: 'english',
            explanation: 'A linear equation in one variable is an equation where the variable has degree 1. Example: 2x + 3 = 7',
            simplifiedExplanation: 'Linear equation = equation with one unknown number',
          ),
        ],
      ),
      Lesson(
        id: 'lesson_sci_8_1_1',
        conceptId: 'concept_sci_8_1_1',
        languageVariants: [
          LanguageVariant(
            language: 'hindi',
            explanation: 'फसल उत्पादन में मिट्टी की तैयारी, बीज बोना, सिंचाई, और कटाई शामिल है।',
            simplifiedExplanation: 'फसल उगाना = बीज बोना, पानी देना, काटना',
          ),
          LanguageVariant(
            language: 'english',
            explanation: 'Crop production involves soil preparation, sowing seeds, irrigation, and harvesting.',
            simplifiedExplanation: 'Growing crops = planting seeds, watering, cutting',
          ),
        ],
      ),
      Lesson(
        id: 'lesson_eng_8_1_1',
        conceptId: 'concept_eng_8_1_1',
        languageVariants: [
          LanguageVariant(
            language: 'hindi',
            explanation: 'यह कहानी प्रथम विश्व युद्ध के दौरान मानवता और करुणा की कहानी है।',
            simplifiedExplanation: 'कहानी = युद्ध में दोस्ती की कहानी',
          ),
          LanguageVariant(
            language: 'english',
            explanation: 'This story is about humanity and compassion during World War I.',
            simplifiedExplanation: 'Story = tale of friendship during war',
          ),
        ],
      ),
    ];

    for (final lesson in lessons) {
      await _db.insertLesson(lesson);
    }
  }

  static Future<void> _seedAssessments() async {
    final assessments = [
      // MCQ Assessment for Rational Numbers
      Assessment(
        id: 'assess_math_8_1_1',
        conceptId: 'concept_math_8_1_1',
        type: AssessmentType.mcq,
        difficultyLevel: 1,
        question: 'Which of the following is a rational number?',
        options: [
          assessment_models.MCQOption(id: 'opt1', text: '√2', isCorrect: false),
          assessment_models.MCQOption(id: 'opt2', text: '3/4', isCorrect: true),
          assessment_models.MCQOption(id: 'opt3', text: 'π', isCorrect: false),
          assessment_models.MCQOption(id: 'opt4', text: 'e', isCorrect: false),
        ],
        hints: [
          'Hint: A rational number can be written as a fraction.',
          'Hint: Think about numbers that can be expressed as p/q where p and q are integers.',
        ],
      ),
      // Numerical Assessment for Linear Equations
      Assessment(
        id: 'assess_math_8_2_1',
        conceptId: 'concept_math_8_2_1',
        type: AssessmentType.numerical,
        difficultyLevel: 1,
        question: 'Solve for x: 2x + 3 = 7',
        correctAnswer: 2.0,
        tolerance: 0.01,
        hints: [
          'Hint: Subtract 3 from both sides first.',
          'Hint: Then divide by 2 to find x.',
        ],
      ),
      // MCQ Assessment for Science
      Assessment(
        id: 'assess_sci_8_1_1',
        conceptId: 'concept_sci_8_1_1',
        type: AssessmentType.mcq,
        difficultyLevel: 1,
        question: 'What is the first step in crop production?',
        options: [
          assessment_models.MCQOption(id: 'opt1', text: 'Harvesting', isCorrect: false),
          assessment_models.MCQOption(id: 'opt2', text: 'Soil preparation', isCorrect: true),
          assessment_models.MCQOption(id: 'opt3', text: 'Irrigation', isCorrect: false),
          assessment_models.MCQOption(id: 'opt4', text: 'Sowing', isCorrect: false),
        ],
        hints: [
          'Hint: Before planting, the soil needs to be ready.',
          'Hint: This step prepares the ground for seeds.',
        ],
      ),
    ];

    for (final assessment in assessments) {
      await _db.insertAssessment(assessment);
    }
  }
}

