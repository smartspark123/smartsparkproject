import '../models/gamification.dart';
import '../models/teacher_analytics.dart';
import '../models/vocabulary.dart';

class TeacherAnalyticsService {
  static final Map<String, ClassAnalytics> _classAnalytics = {};
  static final List<PerformanceAlert> _alerts = [];

  ClassAnalytics? getClassAnalytics(String classId) {
    return _classAnalytics[classId];
  }

  ClassAnalytics getOrCreateClassAnalytics(String classId, String className) {
    if (!_classAnalytics.containsKey(classId)) {
      _classAnalytics[classId] = ClassAnalytics(
        classId: classId,
        className: className,
        students: [],
        difficultWords: [],
        classAverageAccuracy: 0.0,
        totalGamesPlayed: 0,
        lastUpdated: DateTime.now(),
      );
    }
    return _classAnalytics[classId]!;
  }

  // Real-time mock activity removed: students come from the backend.
  // Kept as a no-op for backward compatibility (still called on a timer).
  void tickLiveData() {}

  void updateStudentPerformance(StudentPerformance performance) {
    // Find or create class analytics
    final classAnalytics = getOrCreateClassAnalytics('class1', 'Grade 6 English');
    
    // Update or add student
    final existingIndex = classAnalytics.students.indexWhere(
      (s) => s.studentId == performance.studentId,
    );
    
    if (existingIndex != -1) {
      classAnalytics.students[existingIndex] = performance;
    } else {
      classAnalytics.students.add(performance);
    }
    
    // Recalculate class metrics
    _recalculateClassMetrics(classAnalytics);
    
    // Check for alerts
    _checkForAlerts(performance);
  }

  void _recalculateClassMetrics(ClassAnalytics analytics) {
    // Always reset so removing/emptying students doesn't leave stale numbers.
    analytics.classAverageAccuracy = analytics.students.isEmpty
        ? 0.0
        : analytics.students.fold<double>(0.0, (s, x) => s + x.accuracy) /
            analytics.students.length;
    analytics.totalGamesPlayed =
        analytics.students.fold<int>(0, (s, x) => s + x.gamesPlayed);
    analytics.lastUpdated = DateTime.now();
  }

  void _checkForAlerts(StudentPerformance performance) {
    // Alert 1: score below 60% on consecutive sessions.
    final recent = performance.gameSessions.take(3).toList();
    if (recent.length >= 2 &&
        recent.where((s) => s.accuracy < 0.6).length >= 2) {
      _createAlert(
        performance.studentId,
        performance.studentName,
        AlertType.lowAccuracy,
        'Scored below 60% in consecutive sessions',
      );
    }

    // Alert 2: inactive for 2 or more days.
    final daysSinceActive = DateTime.now().difference(performance.lastActive).inDays;
    if (daysSinceActive >= 2) {
      _createAlert(
        performance.studentId,
        performance.studentName,
        AlertType.inactivity,
        'Student has not been active for $daysSinceActive days',
      );
    }

    // Alert 3: failing the same level three times (3 failed attempts / wrong words).
    if (performance.recentWrongAttempts >= 3) {
      _createAlert(
        performance.studentId,
        performance.studentName,
        AlertType.strugglingWord,
        'Failed the same level 3 times (${performance.recentWrongAttempts} wrong answers)',
      );
    }

    // Alert 4: declining performance across quarters.
    if (performance.quarterProgress.length >= 2) {
      final latest = performance.quarterProgress[performance.quarterProgress.length - 1];
      final previous = performance.quarterProgress[performance.quarterProgress.length - 2];
      if (previous.accuracy - latest.accuracy >= 0.2) {
        _createAlert(
          performance.studentId,
          performance.studentName,
          AlertType.decliningPerformance,
          'Accuracy dropped ${((previous.accuracy - latest.accuracy) * 100).toStringAsFixed(0)}% between quarters',
        );
      }
    }
  }

  void _createAlert(
    String studentId,
    String studentName,
    AlertType type,
    String message,
  ) {
    final alert = PerformanceAlert(
      alertId: 'alert_${DateTime.now().millisecondsSinceEpoch}',
      studentId: studentId,
      studentName: studentName,
      type: type,
      message: message,
      timestamp: DateTime.now(),
    );
    _alerts.add(alert);
  }

  List<PerformanceAlert> getUnresolvedAlerts() {
    return _alerts.where((a) => !a.isResolved).toList();
  }

  void resolveAlert(String alertId) {
    final alert = _alerts.firstWhere((a) => a.alertId == alertId);
    alert.isResolved = true;
  }

  // Record a teacher intervention for a student.
  void logIntervention(String studentId, String notes) {
    final classAnalytics = getOrCreateClassAnalytics('class1', 'Grade 6 English');
    final index = classAnalytics.students.indexWhere((s) => s.studentId == studentId);
    if (index == -1) return;

    final student = classAnalytics.students[index];
    final updated = StudentPerformance(
      studentId: student.studentId,
      lrn: student.lrn,
      studentName: student.studentName,
      totalXP: student.totalXP,
      level: student.level,
      accuracy: student.accuracy,
      gamesPlayed: student.gamesPlayed,
      gamesWon: student.gamesWon,
      currentQuarter: student.currentQuarter,
      isActive: student.isActive,
      quarterProgress: student.quarterProgress,
      strugglingWords: student.strugglingWords,
      gameSessions: student.gameSessions,
      badgesEarned: student.badgesEarned,
      interventions: [
        ...student.interventions,
        Intervention(
          interventionId: 'int_${DateTime.now().millisecondsSinceEpoch}',
          notes: notes,
          date: DateTime.now(),
        ),
      ],
      lastActive: student.lastActive,
    );
    classAnalytics.students[index] = updated;
  }

  void trackWordAttempt(String word, bool isCorrect, String studentId) {
    final classAnalytics = getOrCreateClassAnalytics('class1', 'Grade 6 English');
    
    // Find or create word difficulty entry
    final existingIndex = classAnalytics.difficultWords.indexWhere(
      (w) => w.word == word,
    );
    
    if (existingIndex != -1) {
      final wordDiff = classAnalytics.difficultWords[existingIndex];
      classAnalytics.difficultWords[existingIndex] = WordDifficulty(
        word: wordDiff.word,
        definition: wordDiff.definition,
        totalAttempts: wordDiff.totalAttempts + 1,
        incorrectAttempts: wordDiff.incorrectAttempts + (isCorrect ? 0 : 1),
        difficultyScore: _calculateDifficultyScore(
          wordDiff.totalAttempts + 1,
          wordDiff.incorrectAttempts + (isCorrect ? 0 : 1),
        ),
        studentIds: [...wordDiff.studentIds, studentId],
      );
    } else {
      // Get definition from vocabulary
      final allWords = VocabularyContent.getAllWords();
      final vocabWord = allWords.firstWhere(
        (w) => w.word == word,
        orElse: () => allWords[0],
      );
      
      classAnalytics.difficultWords.add(WordDifficulty(
        word: word,
        definition: vocabWord.definition,
        totalAttempts: 1,
        incorrectAttempts: isCorrect ? 0 : 1,
        difficultyScore: isCorrect ? 0.0 : 1.0,
        studentIds: [studentId],
      ));
    }
    
    // Sort by difficulty
    classAnalytics.difficultWords.sort((a, b) => b.difficultyScore.compareTo(a.difficultyScore));
  }

  double _calculateDifficultyScore(int totalAttempts, int incorrectAttempts) {
    if (totalAttempts == 0) return 0.0;
    return incorrectAttempts / totalAttempts;
  }

  List<WordDifficulty> getMostDifficultWords({int limit = 10}) {
    final classAnalytics = getOrCreateClassAnalytics('class1', 'Grade 6 English');
    return classAnalytics.difficultWords.take(limit).toList();
  }

  StudentPerformance? getStudentPerformance(String studentId) {
    final classAnalytics = getOrCreateClassAnalytics('class1', 'Grade 6 English');
    try {
      return classAnalytics.students.firstWhere((s) => s.studentId == studentId);
    } catch (e) {
      return null;
    }
  }

  // CSV export of the class progress report.
  String exportClassReportCsv() {
    final classAnalytics = getOrCreateClassAnalytics('class1', 'Grade 6 English');
    final buffer = StringBuffer();
    buffer.writeln('SmartSpark Progress Report - ${classAnalytics.className}');
    buffer.writeln('Exported: ${DateTime.now()}');
    buffer.writeln('Class Average Accuracy: ${(classAnalytics.classAverageAccuracy * 100).toStringAsFixed(0)}%');
    buffer.writeln('');
    buffer.writeln('LRN,Student Name,Level,Total XP,Accuracy,Quarter,Quarter Completion,Last Active,Status,Badges');
    for (final student in classAnalytics.students) {
      final status = switch (student.struggleStatus) {
        StruggleStatus.healthy => 'Healthy',
        StruggleStatus.warning => 'At Risk',
        StruggleStatus.atRisk => 'Struggling',
      };
      buffer.writeln(
        '${_csvCell(student.lrn)},'
        '${_csvCell(student.studentName)},'
        '${student.level},'
        '${student.totalXP},'
        '${(student.accuracy * 100).toStringAsFixed(0)}%,'
        '${_quarterLabel(student.currentQuarter)},'
        '${(student.currentQuarterCompletion * 100).toStringAsFixed(0)}%,'
        '${student.lastActive},'
        '$status,'
        '${_csvCell(student.badgesEarned.join('; '))}',
      );
    }
    return buffer.toString();
  }

  String _csvCell(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  String _quarterLabel(Quarter quarter) {
    return 'Q${quarter.index + 1}';
  }

  // Initialize with mock data
  //
  // Replaced by [setStudentsFromBackend]: starts EMPTY (no hardcoded students)
  // so the teacher dashboard shows only real Supabase `students`.
  static void initializeMockData() {
    _classAnalytics['class1'] = ClassAnalytics(
      classId: 'class1',
      className: 'Grade 6 English',
      students: [],
      difficultWords: [],
      classAverageAccuracy: 0.0,
      totalGamesPlayed: 0,
      lastUpdated: DateTime.now(),
    );
    _alerts.clear();
  }

  /// Replaces the class roster with students fetched from the backend.
  void setStudentsFromBackend(List<StudentPerformance> students) {
    final classAnalytics =
        getOrCreateClassAnalytics('class1', 'Grade 6 English');
    classAnalytics.students = students;
    _recalculateClassMetrics(classAnalytics);

    // Rebuild alerts from real data only (drop any previously generated ones).
    _alerts.clear();
    for (final s in students) {
      _checkForAlerts(s);
    }
  }
}
