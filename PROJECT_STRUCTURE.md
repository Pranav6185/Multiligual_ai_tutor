# Project Structure

This document outlines the Flutter app structure following the phases in `plan.md`.

## Folder Structure

```
lib/
├── main.dart                          # App entry point with database initialization
├── core/
│   ├── models/                        # Phase 2: Core Data Models
│   │   ├── student.dart              # Student domain model
│   │   ├── chapter.dart              # Chapter domain model
│   │   ├── concept.dart              # Concept with prerequisites
│   │   ├── lesson.dart               # Lesson with language variants
│   │   ├── assessment.dart           # Assessment (MCQ/Numerical)
│   │   ├── progress.dart             # Progress tracking model
│   │   └── *.g.dart                  # Generated JSON serialization
│   ├── storage/                       # Phase 1: Local Persistence Layer
│   │   └── database_helper.dart      # SQLite with atomic writes & checksums
│   ├── session/                       # Phase 3: Session Lifecycle
│   │   └── session_manager.dart      # Session state machine (start/active/end)
│   ├── config/                        # Phase 0: Configuration
│   │   └── app_config.dart           # App configuration & feature flags
│   └── data/                          # Data seeding
│       └── seed_data.dart            # Initial curriculum data
├── features/
│   ├── curriculum/                    # Phase 4: Curriculum Navigation
│   │   └── curriculum_service.dart   # Chapter & concept retrieval
│   ├── lessons/                       # Phase 5: Lesson Loading
│   │   └── lesson_service.dart       # Bilingual lesson resolver
│   ├── assessment/                    # Phase 6-7: Assessment Engine
│   │   └── assessment_service.dart   # MCQ/Numerical evaluation, hints
│   └── progress/                      # Phase 10: Progress Persistence
│       └── progress_service.dart     # Progress save/retrieve
├── api/
│   └── mock/                          # Mock Network APIs
│       └── mock_api_client.dart      # Future backend integration stubs
└── ui/
    └── screens/                       # Simple UI for low-end devices
        ├── home_screen.dart          # Student login/session start
        ├── chapter_list_screen.dart  # Subject/Grade chapter list
        ├── concept_list_screen.dart  # Concepts within chapter
        ├── lesson_screen.dart        # Bilingual lesson display
        └── assessment_screen.dart    # Assessment with hints & retry

pubspec.yaml                           # Dependencies
README.md                              # Project documentation
plan.md                                # Implementation plan (reference)
spec.md                                # Requirements (reference)
```

## Implementation Status

### ✅ Phase 0: Foundations
- [x] Folder structure initialized
- [x] README with scope and non-goals
- [x] Basic build configuration (pubspec.yaml)
- [x] Environment configuration (app_config.dart)
- [x] App bootstrap (main.dart)

### ✅ Phase 1: Local Persistence Layer
- [x] Storage abstraction (DatabaseHelper)
- [x] SQLite implementation with atomic writes
- [x] Checksum/version tagging for corruption detection
- [x] Progress sync queue for offline-first sync

### ✅ Phase 2: Core Data Models
- [x] Student model
- [x] Chapter model
- [x] Concept model with prerequisites
- [x] Lesson model with language variants
- [x] Assessment model (MCQ/Numerical)
- [x] Progress model with mastery levels

### ✅ Phase 3: Session Lifecycle
- [x] Session state machine (idle → starting → active → ending → ended)
- [x] `/session/start` with local progress loading
- [x] `/session/end` with progress flush

### ✅ Phase 4: Curriculum Navigation
- [x] Chapter list retrieval (offline-first)
- [x] Concept lookup within chapter
- [x] Prerequisite graph traversal

### ✅ Phase 5: Lesson Loading
- [x] Offline lesson loader
- [x] Bilingual explanation resolver (Hindi/English)
- [x] Prerequisite presence indicator

### ✅ Phase 6-7: Assessment Engine
- [x] Assessment attempt initializer
- [x] MCQ evaluation logic
- [x] Numerical answer evaluation
- [x] Hint retrieval system
- [x] Retry mechanism

### ✅ Phase 8: Adaptive Difficulty (Partial)
- [x] Mastery level thresholds
- [x] Difficulty adjustment rules (basic implementation)
- [x] Local-only adaptation logs

### ✅ Phase 10: Progress Persistence
- [x] `/progress/save` with idempotency
- [x] Atomic write mechanism
- [x] Local progress versioning

### 🔄 Phase 9, 11-13: Future Enhancements
- Prerequisite recommendation flow (structure ready)
- Sync engine (queue ready, sync logic pending)
- Doubt resolution gateway (mock API ready)
- Language mapping reinforcement (mock API ready)

## Key Features

1. **Offline-First Architecture**: All core learning flows work without network
2. **Atomic Writes**: SQLite transactions ensure data integrity
3. **Corruption Detection**: Checksums on progress records
4. **Bilingual Support**: Hindi + English lesson variants
5. **Simple UI**: Optimized for 2-3 GB RAM devices
6. **Session Management**: State machine for learning sessions
7. **Progress Tracking**: Mastery levels and attempt tracking

## Database Schema

- `students`: Student profiles
- `chapters`: Curriculum chapters
- `concepts`: Learning concepts with prerequisites
- `lessons`: Lesson content with language variants
- `assessments`: MCQ and numerical assessments
- `progress`: Student progress with checksums
- `progress_sync_queue`: Offline sync queue

## Next Steps

1. Run `flutter pub get` to install dependencies
2. Run `flutter pub run build_runner build` to generate JSON serialization (optional, .g.dart files already provided)
3. Run `flutter run` to start the app
4. Enter a student ID to begin learning session

