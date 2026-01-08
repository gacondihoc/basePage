# Sport Vision - Setup & Development Instructions

## Project Overview
Sport Vision is a Flutter-based sports analysis and visualization application. It provides tools for tracking, analyzing, and visualizing sports performance metrics with support for multiple platforms (iOS, Android, Windows, macOS, Linux, Web).

---

## Prerequisites

Before setting up this project, ensure you have the following installed:

### Required Tools
- **Flutter SDK** (>=3.0.6): [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Dart SDK** (comes with Flutter)
- **Git**: [Install Git](https://git-scm.com/)

### Platform-Specific Requirements

#### iOS Development
- macOS 10.15+
- Xcode 12.0+
- CocoaPods

#### Android Development
- Android Studio or Android SDK Command-line Tools
- Android SDK API Level 21+ (target API 34+)
- Gradle 7.0+

#### Windows Development
- Visual Studio 2022 (with C++ build tools)
- Windows 10/11

#### Web Development
- Chrome or any modern web browser
- No additional setup required

---

## Installation & Setup

### Step 1: Clone the Repository
```bash
git clone <repository-url>
cd sports_vision-main
```

### Step 2: Get Flutter Dependencies
```bash
flutter pub get
```

### Step 3: Generate Build Files (JSON serialization)
```bash
flutter pub run build_runner build
```

### Step 4: Select Target Platform and Run

#### Run on Android
```bash
flutter run -d android
```

#### Run on iOS
```bash
flutter run -d ios
```

#### Run on Windows
```bash
flutter run -d windows
```

#### Run on macOS
```bash
flutter run -d macos
```

#### Run on Linux
```bash
flutter run -d linux
```

#### Run on Web
```bash
flutter run -d chrome
```

---

## Project Structure Overview

```
lib/
├── main.dart                  # Application entry point
└── src/
    ├── app/                   # App configuration & routing
    ├── base/                  # Base classes & abstract models
    ├── models/                # Data models & entities
    ├── screens/               # UI screens/pages
    ├── services/              # Business logic & API services
    ├── theme/                 # Theme & styling configuration
    ├── utils/                 # Utility functions & helpers
    └── widgets/               # Reusable UI components
```

---

## Development Workflow

### 1. Feature Development
- Create a new branch: `git checkout -b feature/feature-name`
- Implement your feature in the appropriate `lib/src/` directory
- Run tests: `flutter test`
- Commit changes: `git commit -m "feat: description"`

### 2. Adding New Models
- Create model class in `lib/src/models/`
- Add JSON serialization annotations using `json_annotation`
- Run build runner: `flutter pub run build_runner build`

### 3. Creating New Screens
- Create screen in `lib/src/screens/`
- Add routing configuration in `lib/src/app/`
- Use `lib/src/widgets/` for reusable components

### 4. State Management
- Use **Flutter Riverpod** (already configured) for state management
- Create providers in relevant service/screen files
- Follow reactive patterns for UI updates

---

## Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/path/to/test.dart
```

---

## Building for Release

### Android Release Build
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Or build App Bundle for Play Store
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS Release Build
```bash
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

### Web Release Build
```bash
flutter build web --release
# Output: build/web/
```

---

## Code Style & Linting

This project uses **Flutter Lints** for code quality.

```bash
# Analyze code
flutter analyze

# Format code
dart format .

# Fix linting issues automatically
dart fix --apply
```

---

## Localization

The app supports multiple languages (English & Japanese) using `easy_localization`.

**Supported languages:**
- English (en)
- Japanese (ja)

**Language files:** `assets/i18n/`

To add a new language:
1. Create new JSON file in `assets/i18n/` (e.g., `es.json`)
2. Add language code to `pubspec.yaml`
3. Update app initialization in `lib/src/app/`

---

## Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `go_router` | Navigation & routing |
| `easy_localization` | Internationalization (i18n) |
| `sqlite3` | Local database |
| `fl_chart` | Data visualization |
| `audioplayers` | Audio playback |
| `json_annotation` | JSON serialization |
| `get_it` | Dependency injection |

---

## Useful Commands

```bash
# Clean build artifacts
flutter clean

# Get package updates
flutter pub upgrade

# Generate code for models
flutter pub run build_runner build

# Watch for changes and rebuild
flutter pub run build_runner watch

# Run the app in debug mode
flutter run

# Run the app in release mode
flutter run --release

# List available devices
flutter devices

# Show detailed error logs
flutter run -v

# Build APK for sharing
flutter build apk
```

---

## Troubleshooting

### Common Issues

**1. "Flutter SDK not found"**
```bash
flutter doctor
# Follow the instructions to fix issues
```

**2. "Dependency resolution failed"**
```bash
flutter pub get
flutter pub upgrade
```

**3. "Build runner issues"**
```bash
flutter pub run build_runner clean
flutter pub run build_runner build
```

**4. "iOS build fails"**
```bash
cd ios
rm -rf Pods
rm Podfile.lock
cd ..
flutter pub get
flutter run
```

---

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes and test thoroughly
4. Submit a pull request with a clear description

---

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Flutter Riverpod Guide](https://riverpod.dev)
- [Go Router Documentation](https://pub.dev/packages/go_router)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

---

**Last Updated:** December 2025
