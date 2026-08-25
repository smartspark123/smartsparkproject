# SmartSpark

SmartSpark is a gamified Flutter application for vocabulary learning with separate **Student** and **Teacher** experiences. Students play vocabulary games, earn XP/badges, track daily goals and streaks, while teachers monitor class analytics and export reports.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter) ![Dart](https://img.shields.io/badge/Dart-%5E3.0-0175C2?logo=dart)

## Features

**Student**
- Authentication (`lib/services/auth_service.dart:1`) with role-based routing
- Games: **Memory Match** (`lib/screens/games/memory_match_screen.dart:1`) and **Word Scramble** (`lib/screens/games/word_scramble_screen.dart:1`)
- Gamification: XP, levels, ranks (`lib/models/gamification.dart:1`, `lib/services/gamification_service.dart:1`), badges (`lib/screens/badges_screen.dart:1`), certificates (`lib/screens/certificate_screen.dart:1`)
- Daily goals & streaks (`lib/services/daily_goal_service.dart:1`), progress tracking (`lib/screens/student_progress_screen.dart:1`, `lib/screens/word_analytics_screen.dart:1`), profile & rank (`lib/screens/profile_screen.dart:1`, `lib/screens/rank_screen.dart:1`)
- Themed dashboard (`lib/theme/dashboard_theme.dart:1`) with assets: `assets/badges/`, `assets/cards/`, `assets/tiles/`, `assets/quests/`, `assets/certificates/`, `assets/title/`

**Teacher**
- Dashboard (`lib/screens/teacher_dashboard_screen.dart:1`) with class analytics (`lib/models/teacher_analytics.dart:1`, `lib/services/teacher_analytics_service.dart:1`)
- Word analytics and export report (`lib/screens/export_report_screen.dart:1`)

## Tech Stack

- **Framework:** Flutter `>=3.0.0 <4.0.0` (`pubspec.yaml:6`)
- **State:** `provider` ^6.1.1
- **Navigation:** `go_router` ^13.0.0
- **Storage:** `shared_preferences` ^2.2.2
- **Networking:** `http` ^1.2.0
- **Serialization:** `json_annotation` ^4.8.1 / `json_serializable` + `build_runner`
- **UI:** `flutter_svg`, `animations`, `cupertino_icons`
- **Lint:** `flutter_lints` ^3.0.1

## Project Structure

```
lib/
  main.dart                          # Entry, MaterialApp + routes (/login, /student-home, /teacher-dashboard)
  models/                            # vocabulary, gamification, teacher_analytics
  services/                          # auth, gamification, daily_goal, teacher_analytics
  screens/
    games/                           # memory_match, word_scramble
    login_screen, student_home, teacher_dashboard, etc.
  theme/                             # dashboard_theme
assets/                              # badges, cards, tiles, quests, certificates, title
android/ ios/ web/ windows/ linux/ macos/
test/widget_test.dart
```

## Getting Started

### Prerequisites
- Flutter SDK 3.x (`flutter --version`)
- Dart SDK >=3.0.0
- Android Studio / Xcode for mobile builds

### Install
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs # if using json_serializable
```

### Run
```bash
flutter run                 # default device
flutter run -d chrome       # web
flutter run -d windows      # windows
```

### Test & Lint
```bash
flutter test
flutter analyze
dart format .
```

### Build
```bash
flutter build apk --release
flutter build appbundle --release
flutter build web
flutter build windows
```

## Assets

Declared in `pubspec.yaml:51`:

```yaml
assets:
  - assets/
  - assets/cards/
  - assets/tiles/
  - assets/quests/
  - assets/certificates/
  - assets/badges/
  - assets/title/
  - bg0.jpg
  - bg1.jpg
  - smartspark_logo.png
```

Place shared images under `assets/` and game tiles/cards under their subfolders.

## Routes

Defined in `lib/main.dart:28`:

- `/login` → `LoginScreen`
- `/student-home` → `StudentHomeScreen`
- `/teacher-dashboard` → `TeacherDashboardScreen`

Orientation locked to portrait (`SystemChrome.setPreferredOrientations` at `lib/main.dart:9`).

## Contributing

1. Create a feature branch: `git checkout -b feat/your-feature`
2. Run `flutter analyze` and `flutter test`
3. Commit and push, then open a PR against `main` at `https://github.com/Hyudaddy/SmartSpark`

## License

No license specified yet. Add a `LICENSE` file if you plan to open-source.

---
Built with Flutter. For Flutter docs see [online documentation](https://docs.flutter.dev/).
