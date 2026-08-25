import 'gamification.dart';
import 'vocabulary.dart';

enum StruggleStatus { healthy, warning, atRisk }

class GameSession {
  final String sessionId;
  final GameType gameType;
  final Quarter quarter;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime playedAt;
  final List<String> wrongWords;

  GameSession({
    required this.sessionId,
    required this.gameType,
    required this.quarter,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.playedAt,
    this.wrongWords = const [],
  });

  double get accuracy => totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;

  String get gameTypeLabel =>
      gameType == GameType.memoryMatch ? 'Memory Match' : 'Word Scramble';
}

class Intervention {
  final String interventionId;
  final String notes;
  final DateTime date;

  Intervention({
    required this.interventionId,
    required this.notes,
    required this.date,
  });
}

class StudentPerformance {
  final String studentId;
  final String lrn;
  final String studentName;
  final int totalXP;
  final int level;
  final double accuracy;
  final int gamesPlayed;
  final int gamesWon;
  final Quarter currentQuarter;
  bool isActive;
  final List<QuarterProgress> quarterProgress;
  final List<String> strugglingWords;
  final List<GameSession> gameSessions;
  final List<String> badgesEarned;
  final List<Intervention> interventions;
  DateTime lastActive;

  StudentPerformance({
    required this.studentId,
    required this.lrn,
    required this.studentName,
    required this.totalXP,
    required this.level,
    required this.accuracy,
    required this.gamesPlayed,
    required this.gamesWon,
    required this.currentQuarter,
    required this.isActive,
    required this.quarterProgress,
    required this.strugglingWords,
    this.gameSessions = const [],
    this.badgesEarned = const [],
    this.interventions = const [],
    required this.lastActive,
  });

  bool get isStruggling => accuracy < 0.6 || strugglingWords.length > 3;

  double get currentQuarterCompletion {
    final qp = quarterProgress
        .where((q) => q.quarter == currentQuarter)
        .toList();
    if (qp.isEmpty) return 0.0;
    return qp.first.completionRate;
  }

  int get recentWrongAttempts {
    return gameSessions.fold<int>(
      0,
      (sum, s) => sum + s.wrongWords.length,
    );
  }

  StruggleStatus get struggleStatus {
    if (accuracy < 0.6 || strugglingWords.length > 3) {
      return StruggleStatus.atRisk;
    }
    if (accuracy < 0.75 || strugglingWords.isNotEmpty) {
      return StruggleStatus.warning;
    }
    return StruggleStatus.healthy;
  }
}

class QuarterProgress {
  final Quarter quarter;
  final int wordsCompleted;
  final int totalWords;
  final double accuracy;
  final DateTime lastPlayed;

  QuarterProgress({
    required this.quarter,
    required this.wordsCompleted,
    required this.totalWords,
    required this.accuracy,
    required this.lastPlayed,
  });

  double get completionRate => totalWords > 0 ? wordsCompleted / totalWords : 0.0;
}

class WordDifficulty {
  final String word;
  final String definition;
  final int totalAttempts;
  final int incorrectAttempts;
  final double difficultyScore;
  final List<String> studentIds;

  WordDifficulty({
    required this.word,
    required this.definition,
    required this.totalAttempts,
    required this.incorrectAttempts,
    required this.difficultyScore,
    required this.studentIds,
  });

  double get errorRate => totalAttempts > 0 ? incorrectAttempts / totalAttempts : 0.0;
}

class ClassAnalytics {
  final String classId;
  final String className;
  List<StudentPerformance> students;
  List<WordDifficulty> difficultWords;
  double classAverageAccuracy;
  int totalGamesPlayed;
  DateTime lastUpdated;

  ClassAnalytics({
    required this.classId,
    required this.className,
    required this.students,
    required this.difficultWords,
    required this.classAverageAccuracy,
    required this.totalGamesPlayed,
    required this.lastUpdated,
  });

  List<StudentPerformance> get strugglingStudents {
    return students.where((s) => s.isStruggling).toList();
  }

  List<StudentPerformance> get topPerformers {
    final sorted = List<StudentPerformance>.from(students)..sort((a, b) => b.totalXP.compareTo(a.totalXP));
    return sorted.take(5).toList();
  }

  List<StudentPerformance> get activeStudents {
    return students.where((s) => s.isActive).toList();
  }

  List<StudentPerformance> get studentsCompletingQuarter {
    return students.where((s) => s.currentQuarterCompletion >= 1.0).toList();
  }
}

class PerformanceAlert {
  final String alertId;
  final String studentId;
  final String studentName;
  final AlertType type;
  final String message;
  final DateTime timestamp;
  bool isResolved;

  PerformanceAlert({
    required this.alertId,
    required this.studentId,
    required this.studentName,
    required this.type,
    required this.message,
    required this.timestamp,
    this.isResolved = false,
  });
}

enum AlertType {
  lowAccuracy,
  inactivity,
  strugglingWord,
  decliningPerformance,
}