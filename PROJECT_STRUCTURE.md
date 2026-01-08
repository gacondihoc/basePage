# Sport Vision - Project Structure Documentation

## Directory Layout

```
sports_vision-main/
│
├── 📄 pubspec.yaml                 # Project dependencies & configuration
├── 📄 analysis_options.yaml        # Linting & analysis configuration
├── 📄 INSTRUCTIONS.md              # Setup & development guide
├── 📄 MEMORYBANK.md                # Architecture & design documentation
├── 📄 PROJECT_STRUCTURE.md         # This file
├── 📄 README.md                    # Basic project information
├── 📄 watcher.dart                 # File watcher utility
│
├── 📁 assets/                      # Static assets
│   ├── fonts/                      # Custom fonts
│   │   └── noto_sans_jp/          # Japanese font files
│   ├── i18n/                       # Internationalization files
│   │   ├── en.json                # English translations
│   │   └── ja.json                # Japanese translations
│   ├── icons/                      # App icons & assets
│   └── sounds/                     # Audio files
│
├── 📁 lib/                         # Main application code
│   ├── main.dart                   # App entry point
│   │
│   └── 📁 src/                     # Source code organized by feature
│       ├── 📁 app/                 # Application setup & routing
│       │   ├── app.dart           # App configuration & initialization
│       │   ├── routing.dart       # Route definitions
│       │   └── ...                 # Other app-level files
│       │
│       ├── 📁 base/                # Abstract base classes
│       │   ├── base_state.dart    # Base state management
│       │   ├── base_model.dart    # Base model classes
│       │   └── ...
│       │
│       ├── 📁 models/              # Data models & entities
│       │   ├── users.dart         # User model (currently open)
│       │   ├── sport_data.dart    # Sports-related models
│       │   ├── analysis.dart      # Analysis models
│       │   └── ...
│       │
│       ├── 📁 screens/             # UI screens/pages
│       │   ├── home_screen.dart   # Home page
│       │   ├── analysis_screen.dart # Analysis page
│       │   ├── user_profile.dart  # User profile page
│       │   └── ...
│       │
│       ├── 📁 services/            # Business logic & external services
│       │   ├── auth_service.dart  # Authentication logic
│       │   ├── api_service.dart   # API interactions
│       │   ├── database_service.dart # SQLite database operations
│       │   └── ...
│       │
│       ├── 📁 theme/               # UI theme & styling
│       │   ├── app_theme.dart     # Main theme configuration
│       │   ├── colors.dart        # Color palette
│       │   ├── typography.dart    # Text styles & fonts
│       │   └── ...
│       │
│       ├── 📁 utils/               # Utility functions & helpers
│       │   ├── constants.dart     # App-wide constants
│       │   ├── extensions.dart    # Dart extension methods
│       │   ├── helpers.dart       # Helper functions
│       │   └── ...
│       │
│       └── 📁 widgets/             # Reusable UI components
│           ├── custom_button.dart # Custom button widget
│           ├── charts.dart        # Chart components
│           ├── cards.dart         # Card widgets
│           └── ...
│
├── 📁 android/                     # Android-specific code
│   ├── build.gradle               # Android build configuration
│   ├── gradle.properties          # Gradle properties
│   ├── settings.gradle            # Gradle settings
│   │
│   └── 📁 app/
│       ├── build.gradle           # App-level build config
│       └── 📁 src/
│           ├── debug/             # Debug build variants
│           ├── main/              # Main source code
│           └── profile/           # Profile build variants
│
├── 📁 ios/                        # iOS-specific code
│   ├── Podfile                    # iOS dependencies
│   │
│   ├── 📁 Flutter/
│   │   ├── AppFrameworkInfo.plist # Flutter framework info
│   │   ├── Debug.xcconfig         # Debug configuration
│   │   └── Release.xcconfig       # Release configuration
│   │
│   ├── 📁 Runner/
│   │   ├── AppDelegate.swift      # iOS app delegate
│   │   ├── Info.plist             # iOS app info
│   │   ├── Runner-Bridging-Header.h # Swift/ObjC bridge
│   │   │
│   │   ├── 📁 Assets.xcassets/
│   │   │   ├── AppIcon.appiconset/ # App icons
│   │   │   └── LaunchImage.imageset/ # Launch screen images
│   │   │
│   │   └── 📁 Base.lproj/
│   │       ├── LaunchScreen.storyboard
│   │       └── Main.storyboard
│   │
│   ├── 📁 Runner.xcodeproj/      # Xcode project configuration
│   └── 📁 Runner.xcworkspace/    # Xcode workspace
│
├── 📁 windows/                    # Windows-specific code
│   ├── CMakeLists.txt             # CMake configuration
│   │
│   ├── 📁 flutter/
│   │   ├── CMakeLists.txt         # Flutter CMake config
│   │   ├── generated_plugin_registrant.cc
│   │   └── generated_plugins.cmake
│   │
│   └── 📁 runner/
│       ├── CMakeLists.txt         # Runner CMake config
│       ├── main.cpp               # Windows app entry point
│       ├── flutter_window.h/cpp   # Flutter window setup
│       ├── utils.h/cpp            # Utility functions
│       └── win32_window.h/cpp     # Win32 window management
│
├── 📁 macos/                      # macOS-specific code
│   ├── Podfile                    # macOS dependencies
│   │
│   ├── 📁 Flutter/
│   │   ├── Flutter-Debug.xcconfig
│   │   ├── Flutter-Release.xcconfig
│   │   └── GeneratedPluginRegistrant.swift
│   │
│   ├── 📁 Runner/
│   │   ├── AppDelegate.swift      # macOS app delegate
│   │   ├── Info.plist
│   │   ├── MainFlutterWindow.swift
│   │   └── 📁 Assets.xcassets/
│   │
│   ├── 📁 Runner.xcodeproj/
│   └── 📁 Runner.xcworkspace/
│
├── 📁 linux/                      # Linux-specific code
│   ├── CMakeLists.txt             # CMake configuration
│   ├── main.cc                    # Linux app entry point
│   ├── my_application.h/cc        # Application setup
│   │
│   └── 📁 flutter/
│       ├── CMakeLists.txt
│       ├── generated_plugin_registrant.cc
│       └── generated_plugins.cmake
│
└── 📁 web/                        # Web-specific code
    ├── index.html                 # Web entry page
    ├── manifest.json              # Web app manifest
    └── 📁 icons/                  # Web app icons
```

---

## Key Directories Explained

### `lib/src/app/`
**Purpose:** Application initialization, routing, and configuration

**Key Files:**
- `app.dart` - Main app widget setup, initialization
- `routing.dart` - Route definitions using Go Router

### `lib/src/base/`
**Purpose:** Abstract base classes and shared model patterns

**Key Files:**
- `base_state.dart` - Base state management class
- `base_model.dart` - Base model with common functionality

### `lib/src/models/`
**Purpose:** Data models representing app entities

**Key Files:**
- `users.dart` - User entity & related models
- `sport_data.dart` - Sports-related data models
- Auto-generated files (`.g.dart`) from JSON serialization

### `lib/src/screens/`
**Purpose:** Complete UI pages/screens

**Contents:** Individual screen widgets that are routed to

### `lib/src/services/`
**Purpose:** Business logic, API calls, database operations

**Key Files:**
- `auth_service.dart` - Authentication logic
- `api_service.dart` - HTTP/REST API calls
- `database_service.dart` - SQLite operations

### `lib/src/theme/`
**Purpose:** Centralized styling and UI configuration

**Key Files:**
- `app_theme.dart` - Theme definition
- `colors.dart` - Color constants
- `typography.dart` - Text styles

### `lib/src/utils/`
**Purpose:** Helper functions and utilities

**Key Files:**
- `constants.dart` - App-wide constants
- `extensions.dart` - Dart language extensions
- `helpers.dart` - Utility functions

### `lib/src/widgets/`
**Purpose:** Reusable UI components

**Contents:** Custom buttons, cards, charts, and other composable widgets

---

## Platform-Specific Directories

| Directory | Purpose |
|-----------|---------|
| `android/` | Android app configuration, build settings, native code |
| `ios/` | iOS app configuration, Swift code, Xcode project |
| `windows/` | Windows desktop app setup, Win32 configuration |
| `macos/` | macOS app setup, Swift code |
| `linux/` | Linux desktop app setup, C++ code |
| `web/` | Web app configuration, HTML entry point |

---

## Asset Organization

| Directory | Contents |
|-----------|----------|
| `assets/fonts/` | Custom font files (Noto Sans JP) |
| `assets/i18n/` | Translation JSON files (English, Japanese) |
| `assets/icons/` | SVG and image icons |
| `assets/sounds/` | Audio files for app sounds |

---

## Configuration Files

| File | Purpose |
|------|---------|
| `pubspec.yaml` | Project dependencies, assets, metadata |
| `analysis_options.yaml` | Dart linting rules & analysis settings |
| `.metadata` | Flutter-generated metadata |
| `.gitignore` | Git ignore rules |

---

## Build Output Directories (Generated)

These are created during build/run but not committed to version control:

```
build/                    # Build artifacts
.dart_tool/              # Dart tooling artifacts
.packages                # Package resolution cache
pubspec.lock             # Dependency lock file
```

---

## Naming Conventions

- **Files:** `snake_case` (e.g., `user_model.dart`, `auth_service.dart`)
- **Classes:** `PascalCase` (e.g., `UserModel`, `AuthService`)
- **Variables & Functions:** `camelCase` (e.g., `userName`, `fetchUserData()`)
- **Constants:** `UPPER_SNAKE_CASE` (e.g., `MAX_RETRIES`, `APP_NAME`)

---

**Last Updated:** December 2025
