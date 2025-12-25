# Multilingual AI Tutor

A Flutter Android mobile application for low-end devices (2-3 GB RAM) that provides offline-first learning for Class 8-9 students.

## Scope

- Mobile app only (no backend implementation yet)
- SQLite for offline persistence with atomic writes
- Core domain models, storage, session lifecycle, learning flow
- Mock network APIs where required
- Simple UI optimized for low-end devices
- Hindi + English lesson support

## Non-Goals

- Backend server implementation
- Board exam preparation or score guarantees
- Replacement of school teachers
- Live teacher or mentor interaction
- Parent dashboards or monitoring tools
- Competitive exam preparation
- Open-ended conversational AI tutoring
- Student-generated content
- Gamification elements (badges, points, streaks)

## Architecture

The app follows a phase-based implementation plan (see `plan.md`):

- **Phase 0**: Foundations
- **Phase 1**: Local Persistence Layer (Offline-first core)
- **Phase 2**: Core Data Models
- **Phase 3**: Session Lifecycle
- **Phase 4-7**: Learning flows (Navigation, Lessons, Assessments)
- **Phase 8-10**: Adaptive difficulty, Prerequisites, Progress
- **Phase 11-13**: Sync, Doubt resolution, Language mapping

## Getting Started

### Quick Start

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Run the App**
   ```bash
   flutter run
   ```

3. **First Run**
   - Enter any Student ID (e.g., "student1")
   - Click "Start Learning Session"
   - Navigate through chapters, concepts, lessons, and assessments

### Detailed Run Steps

See [RUN_STEPS.md](RUN_STEPS.md) for complete step-by-step instructions including:
- Prerequisites setup
- Troubleshooting guide
- Development commands
- Performance notes

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── core/
│   ├── models/              # Domain models
│   ├── storage/             # SQLite storage layer
│   ├── session/             # Session lifecycle
│   └── config/              # Configuration
├── features/
│   ├── curriculum/          # Chapter navigation
│   ├── lessons/             # Lesson loading
│   ├── assessment/          # Assessment engine
│   └── progress/            # Progress tracking
├── api/
│   └── mock/                # Mock network APIs
└── ui/
    └── screens/             # Simple UI screens
```

## Requirements

- Flutter SDK >=3.0.0
- Android device/emulator with 2-3 GB RAM minimum

