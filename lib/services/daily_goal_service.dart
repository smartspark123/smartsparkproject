import 'package:shared_preferences/shared_preferences.dart';

class DailyGoalProgress {
  final int targetXp;
  final int earnedXp;

  const DailyGoalProgress({required this.targetXp, required this.earnedXp});

  bool get isComplete => earnedXp >= targetXp;
  int get remainingXp => (targetXp - earnedXp).clamp(0, targetXp);
  double get progressRatio => (earnedXp / targetXp).clamp(0.0, 1.0);
}

class DailyGoalService {
  static const int dailyTargetXp = 100;
  static const String _keyDate = 'daily_goal_date';
  static const String _keyXp = 'daily_goal_xp';

  Future<DailyGoalProgress> getProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = _todayKey();

    if (prefs.getString(_keyDate) != todayKey) {
      await prefs.setString(_keyDate, todayKey);
      await prefs.setInt(_keyXp, 0);
      return const DailyGoalProgress(
        targetXp: dailyTargetXp,
        earnedXp: 0,
      );
    }

    return DailyGoalProgress(
      targetXp: dailyTargetXp,
      earnedXp: prefs.getInt(_keyXp) ?? 0,
    );
  }

  Future<void> addXp(int amount) async {
    final progress = await getProgress();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyXp, progress.earnedXp + amount);
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}