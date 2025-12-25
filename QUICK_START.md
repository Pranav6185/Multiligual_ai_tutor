# Quick Start Guide

## Prerequisites

- Flutter SDK >=3.0.0
- Android Studio / VS Code with Flutter extensions
- Android device/emulator (2-3 GB RAM minimum)

## Setup Steps

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate JSON Serialization (Optional)**
   ```bash
   flutter pub run build_runner build
   ```
   Note: `.g.dart` files are already provided, but you can regenerate them if needed.

3. **Run the App**
   ```bash
   flutter run
   ```

## First Run

1. When the app starts, you'll see the **Home Screen**
2. Enter any **Student ID** (e.g., "student1")
3. Click **"Start Learning Session"**
4. The app will:
   - Create a default student profile (Grade 8, Hindi preferred)
   - Load sample curriculum data (if first run)
   - Navigate to Chapter List

## Using the App

### Navigation Flow

1. **Home Screen** → Enter Student ID → Start Session
2. **Chapter List** → Select Subject (Math/Science/English) and Grade (8/9)
3. **Concept List** → Select a concept within a chapter
4. **Lesson Screen** → Read bilingual lesson content
5. **Assessment Screen** → Answer questions, use hints, retry if needed

### Features

- **Bilingual Content**: Lessons support Hindi and English
- **Language Simplification**: Tap "Simplify" button for easier explanations
- **Assessments**: MCQ and Numerical questions
- **Hints**: Get contextual hints (up to 2 per assessment)
- **Retry**: Retry incorrect answers (up to 3 attempts)
- **Progress Tracking**: Your progress is saved offline automatically

## Sample Data

The app includes sample data for:
- **Mathematics Grade 8**: Rational Numbers, Linear Equations
- **Science Grade 8**: Crop Production, Microorganisms
- **English Grade 8**: The Best Christmas Present

## Testing Offline Mode

1. Start the app and begin a learning session
2. Turn off WiFi/Mobile data
3. Continue using the app - all features work offline
4. Progress is saved locally and will sync when online

## Troubleshooting

### Database Issues
- If you encounter database errors, delete the app and reinstall
- Database is created automatically on first run

### Missing Data
- Sample data is seeded on first app launch
- If chapters don't appear, check `lib/core/data/seed_data.dart`

### Build Errors
- Run `flutter clean` then `flutter pub get`
- Ensure Flutter SDK version >=3.0.0

## Development Notes

- All core learning flows work **offline-first**
- Progress is saved with atomic writes (crash-safe)
- UI is optimized for low-end devices (simple, minimal)
- Mock APIs are ready for future backend integration

