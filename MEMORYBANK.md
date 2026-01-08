# Sport Vision - Memory Bank & Architecture Guide

## Project Overview

**Sport Vision** is a comprehensive Flutter-based application for sports analysis and performance visualization. The app provides tools to track, analyze, and visualize sports metrics across multiple platforms (iOS, Android, Windows, macOS, Linux, Web).

**Current Version:** 1.0.0+1  
**Flutter SDK Version:** >=3.0.6 <4.0.0  
**Language:** Dart

---

## Architecture Overview

### Architecture Pattern: Clean Architecture with Riverpod

The project follows **Clean Architecture** principles with **state management** handled by **Flutter Riverpod**:

```
UI Layer (Screens & Widgets)
         ↓
State Management Layer (Riverpod Providers)
         ↓
Service Layer (Business Logic)
         ↓
Data Layer (Models & Database)
```

### Key Architectural Principles

1. **Separation of Concerns** - Each layer has distinct responsibilities
2. **Dependency Injection** - Using `get_it` for singleton management
3. **Reactive State Management** - Riverpod for reactive UI updates
4. **JSON Serialization** - Using `json_annotation` for type-safe data parsing
5. **Multi-platform Support** - Single codebase for all platforms

---

## Core Dependencies & Their Roles

| Package | Version | Role |
|---------|---------|------|
| `flutter_riverpod` | ^2.3.2 | State management & dependency injection |
| `go_router` | ^14.3.0 | App navigation & routing |
| `easy_localization` | ^3.0.1 | Internationalization (i18n) support |
| `sqlite3` | ^1.4.3 | Local database |
| `sqlite3_flutter_libs` | ^0.5.30 | SQLite bindings for Flutter |
| `fl_chart` | ^0.64.0 | Data visualization & charts |
| `audioplayers` | ^6.2.0 | Audio playback functionality |
| `flutter_svg` | ^2.0.16 | SVG image rendering |
| `device_info_plus` | ^10.1.0 | Device information |
| `path_provider` | ^2.1.5 | File system path access |
| `window_manager` | ^0.4.3 | Desktop window management |
| `stroke_text` | ^1.0.0 | Text with stroke styling |
| `json_annotation` | ^4.9.0 | JSON serialization metadata |
| `json_serializable` | ^6.8.0 | JSON serialization code generation |
| `intl` | ^0.19.0 | Internationalization utilities |
| `build_runner` | ^2.4.11 | Code generation runner |
| `flutter_lints` | ^2.0.0 | Code quality linting |

---

## Project Structure Breakdown

### `lib/src/app/`
**Responsibility:** Application-level setup and navigation

**Contains:**
- App initialization and configuration
- Route definitions (Go Router setup)
- App-level state providers
- Dependency setup

**Key Concepts:**
- Single source of truth for all routes
- Global app settings
- Theme provider setup

### `lib/src/base/`
**Responsibility:** Abstract base classes and shared patterns

**Contains:**
- Base state classes
- Base model classes with common functionality
- Abstract interfaces

**Usage:**
- Provides reusable foundations
- Reduces code duplication
- Enforces consistent patterns

### `lib/src/models/`
**Responsibility:** Data entities and models

**Key Files:**
- `users.dart` - User entity with profile information
- Additional models for sports data, analysis, etc.

**Features:**
- JSON serialization with `@JsonSerializable()`
- Strong typing with Dart
- Auto-generated `.g.dart` files from `json_annotation`

**Generation:**
```bash
flutter pub run build_runner build
```

### `lib/src/screens/`
**Responsibility:** Complete UI pages

**Structure:**
- Full-screen widgets
- Screen-level state management
- Navigation handling

**Naming Convention:** `{feature}_screen.dart`

### `lib/src/services/`
**Responsibility:** Business logic and external integrations

**Key Service Types:**

1. **AuthService** - Authentication & user management
   - Login/logout logic
   - Token management
   - User validation

2. **ApiService** - HTTP/REST API calls
   - External data fetching
   - Data synchronization
   - Network error handling

3. **DatabaseService** - SQLite database operations
   - Local data persistence
   - CRUD operations
   - Data caching

**Pattern:** Services are often wrapped in Riverpod providers for state management

### `lib/src/theme/`
**Responsibility:** Centralized UI styling

**Contains:**
- Color palette definitions
- Typography (text styles)
- Theme configuration
- Responsive design utilities

**Usage:**
- Ensures design consistency
- Simplifies theme switching
- Centralizes style updates

### `lib/src/utils/`
**Responsibility:** Helper functions and utilities

**Categories:**

1. **Constants** - App-wide constant values
   - `MAX_RETRIES`, `API_TIMEOUT`, `APP_NAME`

2. **Extensions** - Dart extension methods
   - String, DateTime, List utilities
   - Custom method additions

3. **Helpers** - Utility functions
   - Validation functions
   - Formatting utilities
   - Common calculations

### `lib/src/widgets/`
**Responsibility:** Reusable UI components

**Examples:**
- Custom buttons and input fields
- Chart components
- Card layouts
- Dialog widgets
- Loading indicators

**Benefits:**
- Reusability across screens
- Consistent UI patterns
- Easier maintenance

---

## State Management Strategy

### Riverpod Providers Pattern

```dart
// Simple provider (read-only)
final userProvider = StateProvider<User>((ref) => User());

// Async provider (API calls)
final fetchUserProvider = FutureProvider<User>((ref) async {
  return await apiService.getUser();
});

// State notifier (for mutable state)
final userNotifierProvider = StateNotifierProvider<UserNotifier, User>(
  (ref) => UserNotifier()
);

// Family modifier (parameterized providers)
final getUserByIdProvider = FutureProvider.family<User, String>(
  (ref, userId) async => await apiService.getUserById(userId)
);
```

### Best Practices

1. **Immutable State** - Use immutable data classes
2. **Provider Families** - Use `.family` for parameterized providers
3. **Error Handling** - Handle AsyncValue states properly
4. **Provider Scope** - Understand provider lifecycle

---

## Data Flow Architecture

```
User Input
    ↓
Screen Widget
    ↓
Riverpod Provider (State)
    ↓
Service Layer (Business Logic)
    ↓
Data Layer (API/Database)
    ↓
Response
    ↓
UI Update (Automatic via Riverpod)
```

---

## Localization (i18n)

**Supported Languages:**
- English (en)
- Japanese (ja)

**File Location:** `assets/i18n/`

**JSON Structure:**
```json
{
  "app_name": "Sport Vision",
  "home": "Home",
  "analysis": "Analysis"
}
```

**Implementation:**
```dart
Text('app_name'.tr()) // Automatic translation
```

---

## Database Design

### SQLite Implementation

- **Library:** `sqlite3` with `sqlite3_flutter_libs`
- **Access:** DatabaseService handles all operations
- **Pattern:** Repository pattern for data access

**Key Concepts:**
- Local data persistence
- Offline-first capability
- Cached data management

---

## Common Patterns

### 1. Async Data Fetching
```dart
final dataProvider = FutureProvider<Data>((ref) async {
  final service = ref.watch(apiServiceProvider);
  return await service.fetchData();
});
```

### 2. Error Handling
```dart
// In UI
final asyncValue = ref.watch(dataProvider);
asyncValue.when(
  data: (data) => Text(data.toString()),
  loading: () => CircularProgressIndicator(),
  error: (err, st) => Text('Error: $err'),
);
```

### 3. Form Validation
```dart
final formValidationProvider = StateProvider<bool>((ref) {
  // Validation logic
  return isValid;
});
```

---

## Performance Considerations

1. **Code Generation** - Use `build_runner` for optimization
2. **Widget Rebuilds** - Riverpod handles dependency tracking
3. **Lazy Loading** - Routes are loaded on-demand with Go Router
4. **Asset Optimization** - SVG format for scalable icons
5. **Database Indexing** - Optimize SQLite queries

---

## Testing Strategy

**Test Types:**
- **Unit Tests** - Service & utility testing
- **Widget Tests** - UI component testing
- **Integration Tests** - Full app flow testing

**Testing Libraries:**
- `flutter_test` (built-in)
- Consider adding: `mockito`, `integration_test`

---

## Deployment Configuration

### iOS
- **Minimum Target:** iOS 11.0+
- **Configuration:** `ios/Runner/Info.plist`
- **Signing:** Managed through Xcode

### Android
- **Min SDK:** API 21 (Android 5.0)
- **Target SDK:** API 34+
- **Configuration:** `android/app/build.gradle`

### Web
- **Browser Support:** Modern browsers (Chrome, Safari, Firefox, Edge)
- **Build Output:** `build/web/`

### Desktop
- **Windows:** Windows 10/11 support via CMake
- **macOS:** Minimum macOS 10.15
- **Linux:** Requires basic desktop libraries

---

## Development Best Practices

### Code Organization
1. **One Class Per File** - Except closely related classes
2. **Imports Grouped** - Flutter, packages, local imports
3. **Const Constructors** - When possible for performance

### Documentation
1. **Inline Comments** - For complex logic
2. **Doc Comments** - For public APIs (///)
3. **README Files** - In each major directory

### Git Workflow
1. **Feature Branches** - `feature/description`
2. **Commit Messages** - Clear, descriptive (feat:, fix:, docs:)
3. **Pull Requests** - Before merging to main

---

## Troubleshooting Guide

### Common Issues & Solutions

**Issue:** Code generation not working
```bash
Solution: flutter pub run build_runner clean
         flutter pub run build_runner build
```

**Issue:** Dependency conflicts
```bash
Solution: flutter pub get
         flutter pub upgrade
```

**Issue:** Platform-specific build failures
```bash
Solution: Run flutter doctor to diagnose
         Follow platform-specific setup guides
```

---

## Future Enhancements

**Planned Features:**
- Advanced analytics dashboard
- Real-time data synchronization
- Cloud backup & sync
- Performance optimization
- Additional language support

**Technical Debt:**
- Increase test coverage
- Performance profiling
- Code refactoring
- Documentation improvements

---

## Key Metrics & Constants

- **App Version:** 1.0.0+1
- **Flutter SDK:** >=3.0.6 <4.0.0
- **Minimum Dart:** 3.0.6
- **Supported Platforms:** 6 (iOS, Android, Windows, macOS, Linux, Web)
- **Supported Languages:** 2 (English, Japanese)

---

## Resources & References

- **Flutter Docs:** https://flutter.dev/docs
- **Riverpod Guide:** https://riverpod.dev
- **Go Router:** https://pub.dev/packages/go_router
- **SQLite3:** https://pub.dev/packages/sqlite3
- **Dart Language:** https://dart.dev/guides

---

## Team Notes

**Coding Standards:**
- Follow Dart style guide
- Use `flutter analyze` for linting
- Format with `dart format`

**Review Checklist:**
- [ ] Code follows naming conventions
- [ ] Functions are well-documented
- [ ] Error handling is implemented
- [ ] Tests are included
- [ ] No hardcoded values (use constants)
- [ ] Responsive design implemented

---

**Last Updated:** December 2025  
**Document Owner:** Development Team  
**Status:** Active & Maintained
