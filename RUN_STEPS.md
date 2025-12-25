# Run Steps - Multilingual Tutor App

## Prerequisites

1. **Install Flutter SDK** (if not already installed)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation:
     ```bash
     flutter doctor
     ```

2. **Install Android Studio** (for Android development)
   - Download from: https://developer.android.com/studio
   - Install Android SDK and set up an emulator OR
   - Connect a physical Android device via USB with USB debugging enabled

3. **Verify Flutter Setup**
   ```bash
   flutter doctor
   ```
   Ensure Android toolchain is properly configured.

## Step-by-Step Run Instructions

### Step 1: Navigate to Project Directory
```bash
cd C:\Users\DSi\Desktop\techfesta
```

### Step 2: Install Dependencies
```bash
flutter pub get
```
This will download all required packages from `pubspec.yaml`:
- sqflite (SQLite database)
- provider (state management)
- uuid, intl, path (utilities)
- json_annotation, json_serializable (JSON serialization)

### Step 3: Check for Connected Devices
```bash
flutter devices
```
You should see at least one device listed (emulator or physical device).

### Step 4: Run the App

**Option A: Run on Connected Device/Emulator**
```bash
flutter run
```

**Option B: Run on Specific Device**
```bash
flutter run -d <device-id>
```
(Use device ID from `flutter devices` output)

**Option C: Run in Release Mode (for performance testing)**
```bash
flutter run --release
```

### Step 5: Wait for Build and Launch
- Flutter will compile the app (first build may take 2-5 minutes)
- The app will automatically launch on your device/emulator
- You should see the "Multilingual Tutor" home screen

## First Run Experience

1. **Home Screen**: Enter any Student ID (e.g., "student1", "test123")
2. **Click "Start Learning Session"**: App creates student profile and loads sample data
3. **Chapter List Screen**: Select subject (Mathematics/Science/English) and grade (8/9)
4. **Concept List**: Choose a concept to learn
5. **Lesson Screen**: Read bilingual content, tap "Simplify" for easier explanations
6. **Assessment Screen**: Answer questions, use hints, retry if needed

## Troubleshooting

### Issue: "flutter: command not found"
**Solution**: Add Flutter to your PATH or use full path to Flutter executable

### Issue: "No devices found"
**Solution**: 
- Start Android emulator from Android Studio
- OR connect physical device and enable USB debugging
- Run `flutter devices` again

### Issue: "Gradle build failed"
**Solution**:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: "Package not found" or dependency errors
**Solution**:
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Issue: Database errors on first run
**Solution**: 
- Delete the app from device/emulator
- Reinstall: `flutter run`
- Database is created automatically with sample data

### Issue: App crashes on startup
**Solution**:
- Check Flutter version: `flutter --version` (should be >=3.0.0)
- Check device RAM (minimum 2-3 GB)
- Check logs: `flutter run --verbose`

## Development Commands

### Hot Reload (while app is running)
- Press `r` in terminal to hot reload
- Press `R` to hot restart
- Press `q` to quit

### Build APK (for distribution)
```bash
flutter build apk
```
APK will be in: `build/app/outputs/flutter-apk/app-release.apk`

### Build App Bundle (for Play Store)
```bash
flutter build appbundle
```

### Run Tests
```bash
flutter test
```

### Check Code Formatting
```bash
flutter analyze
```

### Format Code
```bash
flutter format lib/
```

## Quick Test Checklist

After running the app, verify:

- [ ] App launches without errors
- [ ] Home screen displays correctly
- [ ] Can enter Student ID and start session
- [ ] Chapter list loads (should show sample chapters)
- [ ] Can navigate to concepts
- [ ] Lesson screen displays bilingual content
- [ ] Assessment screen shows questions
- [ ] Can submit answers and get feedback
- [ ] Progress is saved (restart app, same student ID should resume)

## Performance Notes

- **First Launch**: May take 10-15 seconds (database initialization + data seeding)
- **Subsequent Launches**: Should be faster (2-5 seconds)
- **Low-End Devices**: UI is optimized, but first build may be slower
- **Offline Mode**: All features work without internet after first run

## Additional Resources

- Flutter Documentation: https://flutter.dev/docs
- SQLite (sqflite): https://pub.dev/packages/sqflite
- Provider State Management: https://pub.dev/packages/provider

