# 🎬 Guide: Add Silent Looping Video to Home Page

## 📋 Requirements Summary
1. **Display silent video on home page** that loops continuously
2. **Add toggle in settings** to turn video display on/off
3. **Customer provides video file** (will be added to assets folder)

---

## 📑 Step-by-Step Implementation

### **STEP 1: Add Video Player Dependencies**

**File:** `pubspec.yaml`

Add the `video_player` package to handle video playback:

```yaml
dependencies:
  video_player: ^2.8.2
```

Then run:
```bash
flutter pub get
```

---

### **STEP 2: Add Video Asset to Project**

1. Create a new folder in your project:
   ```
   assets/
   └── videos/
       └── home_background.mp4  (customer's video file)
   ```

2. Update `pubspec.yaml` to include video assets:
   ```yaml
   flutter:
     assets:
       - assets/i18n/
       - assets/videos/
   ```

---

### **STEP 3: Extend Setting Model to Support Video Display Toggle**

**File:** `lib/src/models/setting.dart`

Add a new field to store the video display preference:

```dart
class Setting {
  Setting({
    required this.settingId,
    required this.group,
    required this.scoreIndex,
    required this.position,
    required this.contrast,
    required this.isVideoEnabled,  // NEW FIELD
    required this.createdAt,
  });

  final int settingId;
  final int group;
  final int scoreIndex;
  final int? position;
  final int? contrast;
  final bool isVideoEnabled;  // NEW FIELD
  final DateTime createdAt;

  Setting copyWith({
    int? position,
    bool? isVideoEnabled,  // NEW PARAMETER
  }) {
    return Setting(
      settingId: settingId,
      group: group,
      scoreIndex: scoreIndex,
      position: position,
      contrast: contrast,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,  // NEW LINE
      createdAt: createdAt,
    );
  }

  factory Setting.fromMap(Map<String, dynamic> map) {
    return Setting(
      settingId: map['setting_id'] as int,
      group: map['group_index'] as int,
      scoreIndex: map['score_index'] as int,
      position: map['position'] as int,
      contrast: map['contrast'] as int,
      isVideoEnabled: (map['is_video_enabled'] as int?) ?? 1 == 1,  // DEFAULT: enabled
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'setting_id': settingId,
      'group': group,
      'score_index': scoreIndex,
      'position': position,
      'contrast': contrast,
      'is_video_enabled': isVideoEnabled ? 1 : 0,  // CONVERT TO INT FOR DB
      'created_at': createdAt.toIso8601String(),
    };
  }
```

**Update Database Schema:**

```dart
static void createTables(Database db) {
  db.execute('''
    CREATE TABLE IF NOT EXISTS setting (
      setting_id INTEGER PRIMARY KEY AUTOINCREMENT,
      group_index INTEGER NOT NULL,
      score_index INTEGER NOT NULL,
      position INTEGER NOT NULL,
      contrast INTEGER NOT NULL DEFAULT 100,
      is_video_enabled INTEGER NOT NULL DEFAULT 1,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (setting_id) REFERENCES setting(setting_id)
    );
  ''');
}
```

---

### **STEP 4: Create Video Player Widget**

**File:** `lib/src/widgets/app_video_player.dart` (NEW FILE)

```dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class AppVideoPlayer extends StatefulWidget {
  final String videoAssetPath;
  final bool isEnabled;

  const AppVideoPlayer({
    Key? key,
    required this.videoAssetPath,
    required this.isEnabled,
  }) : super(key: key);

  @override
  State<AppVideoPlayer> createState() => _AppVideoPlayerState();
}

class _AppVideoPlayerState extends State<AppVideoPlayer> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    _controller = VideoPlayerController.asset(widget.videoAssetPath)
      ..initialize().then((_) {
        if (mounted && widget.isEnabled) {
          _controller.setLooping(true);
          _controller.play();
        }
        setState(() {});
      }).catchError((error) {
        debugPrint('Video initialization error: $error');
      });
  }

  @override
  void didUpdateWidget(AppVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Handle video enable/disable toggle
    if (oldWidget.isEnabled != widget.isEnabled) {
      if (widget.isEnabled) {
        _controller.play();
      } else {
        _controller.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: VideoPlayer(_controller),
    );
  }
}
```

---

### **STEP 5: Update Home Provider**

**File:** `lib/src/screens/home/home_provider.dart`

Add video display state:

```dart
class HomeState {
  HomeState({
    required this.isUserIdEmpty,
    required this.isUserIdFormat,
    required this.targetPatterns,
    required this.selectedPatternId,
    required this.isVideoEnabled,  // NEW FIELD
  });

  bool isUserIdEmpty;
  bool isUserIdFormat;
  List<TargetPattern> targetPatterns;
  int selectedPatternId;
  bool isVideoEnabled;  // NEW FIELD

  HomeState copyWith({
    bool? isUserIdEmpty,
    bool? isUserIdFormat,
    List<TargetPattern>? targetPatterns,
    int? selectedPatternId,
    bool? isVideoEnabled,  // NEW PARAMETER
  }) {
    return HomeState(
      isUserIdEmpty: isUserIdEmpty ?? this.isUserIdEmpty,
      isUserIdFormat: isUserIdFormat ?? this.isUserIdFormat,
      targetPatterns: targetPatterns ?? this.targetPatterns,
      selectedPatternId: selectedPatternId ?? this.selectedPatternId,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,  // NEW LINE
    );
  }
}

// In HomeNotifier class, initialize:
HomeState(
  isUserIdEmpty: true,
  isUserIdFormat: false,
  targetPatterns: [],
  selectedPatternId: 0,
  isVideoEnabled: true,  // DEFAULT: enabled
)
```

---

### **STEP 6: Update Home Screen to Display Video**

**File:** `lib/src/screens/home/home_screen.dart`

Add the video widget at the top of the home page:

```dart
import 'package:sport_vision/src/widgets/app_video_player.dart';

class _HomeState extends ConsumerState<HomeScreen> {
  final _provider = HomeNotifier.provider;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
    _loadVideoSetting();
  }

  void _loadVideoSetting() async {
    // Load video preference from settings
    final databaseHelper = locator<DatabaseHelper>();
    final result = databaseHelper.db.select(
      'SELECT is_video_enabled FROM setting LIMIT 1'
    );
    if (result.isNotEmpty) {
      final isEnabled = (result.first['is_video_enabled'] as int) == 1;
      ref.read(_provider.notifier).setVideoEnabled(isEnabled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    
    return AppLayout(
      isLoggedIn: false,
      isClose: true,
      child: LayoutBuilder(builder: (context, constraints) {
        final scale = MediaQuery.of(context).devicePixelRatio > 1.3 
            ? 1.3 
            : MediaQuery.of(context).devicePixelRatio;
        
        return Stack(
          children: [
            // VIDEO BACKGROUND - ADD THIS
            if (watch.isVideoEnabled)
              Positioned.fill(
                child: AppVideoPlayer(
                  videoAssetPath: 'assets/videos/home_background.mp4',
                  isEnabled: watch.isVideoEnabled,
                ),
              ),
            
            // EXISTING CONTENT
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ... existing content ...
              ],
            ),
          ],
        );
      }),
    );
  }
}
```

Add method to HomeNotifier:

```dart
void setVideoEnabled(bool isEnabled) {
  state = state.copyWith(isVideoEnabled: isEnabled);
}
```

---

### **STEP 7: Add Video Toggle to Settings Screen**

**File:** `lib/src/screens/setting/setting_screen.dart`

Add a toggle switch in the settings UI:

```dart
// In the settings body building method, add:
Widget _buildVideoToggle(double scale) {
  final watch = ref.watch(_provider);
  final read = ref.read(_provider.notifier);
  
  return Container(
    padding: EdgeInsets.all(getSize(20)),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          '動画の表示',  // "Video Display"
          style: TextStyle(
            fontSize: 18 / scale,
            fontWeight: FontWeight.w600,
          ),
        ),
        Switch(
          value: watch.isVideoEnabled,
          onChanged: (value) {
            read.updateVideoSetting(value);
          },
          activeColor: AppColors.CL_007BFF,
        ),
      ],
    ),
  );
}
```

---

### **STEP 8: Update Setting Provider**

**File:** `lib/src/screens/setting/setting_provider.dart`

Add video setting management:

```dart
class SettingState {
  SettingState({
    // ... existing fields ...
    required this.isVideoEnabled,  // NEW FIELD
  });

  // ... existing fields ...
  final bool isVideoEnabled;  // NEW FIELD

  SettingState copyWith({
    // ... existing parameters ...
    bool? isVideoEnabled,  // NEW PARAMETER
  }) {
    return SettingState(
      // ... existing fields ...
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,  // NEW LINE
    );
  }
}

// In SettingNotifier class:
void updateVideoSetting(bool isEnabled) {
  // Update in memory
  state = state.copyWith(isVideoEnabled: isEnabled);
  
  // Update in database
  final result = databaseHelper.db.select(
    'SELECT setting_id FROM setting LIMIT 1'
  );
  
  if (result.isNotEmpty) {
    final settingId = result.first['setting_id'] as int;
    databaseHelper.db.execute(
      'UPDATE setting SET is_video_enabled = ? WHERE setting_id = ?',
      [isEnabled ? 1 : 0, settingId],
    );
  }
}

void getSettingOther() {
  final result = databaseHelper.db.select('SELECT * FROM setting LIMIT 1');
  if (result.isNotEmpty) {
    final isVideoEnabled = (result.first['is_video_enabled'] as int?) ?? 1 == 1;
    state = state.copyWith(isVideoEnabled: isVideoEnabled);
  }
}
```

---

## 🔄 Summary of Changes

| Component | Change | Purpose |
|-----------|--------|---------|
| **pubspec.yaml** | Add `video_player: ^2.8.2` | Video playback support |
| **assets/** | Add `videos/home_background.mp4` | Customer's video file |
| **Setting model** | Add `isVideoEnabled` field | Store video preference |
| **Database schema** | Add `is_video_enabled` column | Persist video setting |
| **AppVideoPlayer widget** | NEW | Reusable video player component |
| **HomeScreen** | Embed video in Stack | Display video on home page |
| **HomeProvider** | Add video state | Manage video display state |
| **SettingScreen** | Add toggle switch | Allow user to control video |
| **SettingProvider** | Add video methods | Handle video preference logic |

---

## 🎯 Testing Checklist

- [ ] Video displays on home page and loops continuously
- [ ] Video plays without audio
- [ ] Toggle switch in settings controls video visibility
- [ ] Video preference persists after app restart
- [ ] Video stops playing when toggled off
- [ ] Video resumes playing when toggled on
- [ ] App doesn't crash with/without video file
- [ ] Performance is acceptable (no frame drops)

---

## 📝 Notes

- Video will be stretched to fit the screen (adjust `AspectRatio` if needed)
- Make sure the video file is in `.mp4` or supported format
- Customer's video should have no audio track
- Video loops indefinitely when enabled
- Consider adding fade-in/fade-out effects if needed
