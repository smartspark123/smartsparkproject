import '../models/gamification.dart';
import '../models/teacher_analytics.dart';
import '../models/vocabulary.dart';

class TeacherAnalyticsService {
  static final Map<String, ClassAnalytics> _classAnalytics = {};
  static final List<PerformanceAlert> _alerts = [];
  static int _tick = 0;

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

  // Simulates real-time activity so the dashboard "updates every 2 seconds".
  void tickLiveData() {
    final classAnalytics = _classAnalytics['class1'];
    if (classAnalytics == null) return;

    _tick++;
    final now = DateTime.now();
    for (var i = 0; i < classAnalytics.students.length; i++) {
      final student = classAnalytics.students[i];
      // Deterministic-ish mock: activity cycles through students.
      final active = ((_tick + i) % 4) == 0;
      student.isActive = active;
      if (active) {
        student.lastActive = now;
      }
    }
    classAnalytics.lastUpdated = now;
  }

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
    if (analytics.students.isEmpty) return;

    final totalAccuracy = analytics.students.fold<double>(
      0.0,
      (sum, student) => sum + student.accuracy,
    );
    analytics.classAverageAccuracy = totalAccuracy / analytics.students.length;

    analytics.totalGamesPlayed = analytics.students.fold<int>(
      0,
      (sum, student) => sum + student.gamesPlayed,
    );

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
  static void initializeMockData() {
    final classAnalytics = ClassAnalytics(
      classId: 'class1',
      className: 'Grade 6 English',
      students: [
        StudentPerformance(
          studentId: 'student1',
          lrn: 'LRN-2023-0001',
          studentName: 'Alice Johnson',
          totalXP: 2500,
          level: 5,
          accuracy: 0.85,
          gamesPlayed: 20,
          gamesWon: 15,
          currentQuarter: Quarter.quarter2,
          isActive: true,
          quarterProgress: [
            QuarterProgress(
              quarter: Quarter.quarter1,
              wordsCompleted: 8,
              totalWords: 8,
              accuracy: 0.90,
              lastPlayed: DateTime.now().subtract(const Duration(days: 2)),
            ),
            QuarterProgress(
              quarter: Quarter.quarter2,
              wordsCompleted: 6,
              totalWords: 8,
              accuracy: 0.80,
              lastPlayed: DateTime.now().subtract(const Duration(minutes: 5)),
            ),
          ],
          strugglingWords: ['Hypothesis', 'Innovation'],
          gameSessions: [
            GameSession(
              sessionId: 's1',
              gameType: GameType.wordScramble,
              quarter: Quarter.quarter2,
              score: 120,
              correctAnswers: 5,
              totalQuestions: 6,
              playedAt: DateTime.now().subtract(const Duration(minutes: 5)),
              wrongWords: ['Hypothesis'],
            ),
          ],
          badgesEarned: ['Novice', 'Apprentice', 'Hot Streak', 'Quarter 1 Complete'],
          interventions: [
            Intervention(
              interventionId: 'int_1',
              notes: 'Reviewed Hypothesis and Innovation with flashcards',
              date: DateTime.now().subtract(const Duration(days: 1)),
            ),
          ],
          lastActive: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        StudentPerformance(
          studentId: 'student2',
          lrn: 'LRN-2023-0002',
          studentName: 'Bob Smith',
          totalXP: 1800,
          level: 4,
          accuracy: 0.65,
          gamesPlayed: 15,
          gamesWon: 10,
          currentQuarter: Quarter.quarter1,
          isActive: false,
          quarterProgress: [
            QuarterProgress(
              quarter: Quarter.quarter1,
              wordsCompleted: 8,
              totalWords: 8,
              accuracy: 0.70,
              lastPlayed: DateTime.now().subtract(const Duration(days: 3)),
            ),
          ],
          strugglingWords: ['Abundant', 'Capacity', 'Decline', 'Enhance'],
          gameSessions: [
            GameSession(
              sessionId: 's1',
              gameType: GameType.memoryMatch,
              quarter: Quarter.quarter1,
              score: 80,
              correctAnswers: 4,
              totalQuestions: 8,
              playedAt: DateTime.now().subtract(const Duration(days: 3)),
              wrongWords: ['Abundant', 'Capacity'],
            ),
            GameSession(
              sessionId: 's2',
              gameType: GameType.wordScramble,
              quarter: Quarter.quarter1,
              score: 60,
              correctAnswers: 3,
              totalQuestions: 6,
              playedAt: DateTime.now().subtract(const Duration(days: 3)),
              wrongWords: ['Decline', 'Enhance', 'Abundant'],
            ),
          ],
          badgesEarned: ['Novice', 'Quarter 1 Complete'],
          interventions: [],
          lastActive: DateTime.now().subtract(const Duration(days: 3)),
        ),
        StudentPerformance(
          studentId: 'student3',
          lrn: 'LRN-2023-0003',
          studentName: 'Carol Williams',
          totalXP: 3200,
          level: 6,
          accuracy: 0.92,
          gamesPlayed: 25,
          gamesWon: 20,
          currentQuarter: Quarter.quarter2,
          isActive: true,
          quarterProgress: [
            QuarterProgress(
              quarter: Quarter.quarter1,
              wordsCompleted: 8,
              totalWords: 8,
              accuracy: 0.95,
              lastPlayed: DateTime.now().subtract(const Duration(hours: 12)),
            ),
            QuarterProgress(
              quarter: Quarter.quarter2,
              wordsCompleted: 8,
              totalWords: 8,
              accuracy: 0.88,
              lastPlayed: DateTime.now().subtract(const Duration(hours: 6)),
            ),
          ],
          strugglingWords: [],
          gameSessions: [
            GameSession(
              sessionId: 's1',
              gameType: GameType.memoryMatch,
              quarter: Quarter.quarter2,
              score: 200,
              correctAnswers: 8,
              totalQuestions: 8,
              playedAt: DateTime.now().subtract(const Duration(hours: 6)),
            ),
            GameSession(
              sessionId: 's2',
              gameType: GameType.wordScramble,
              quarter: Quarter.quarter2,
              score: 180,
              correctAnswers: 6,
              totalQuestions: 6,
              playedAt: DateTime.now().subtract(const Duration(hours: 5)),
            ),
          ],
          badgesEarned: ['Novice', 'Apprentice', 'Expert', 'Quarter 1 Complete', 'Quarter 2 Complete'],
          interventions: [],
          lastActive: DateTime.now().subtract(const Duration(hours: 6)),
        ),
      ],
      difficultWords: [
        WordDifficulty(
          word: 'Hypothesis',
          definition: 'A proposed explanation or prediction that can be tested',
          totalAttempts: 15,
          incorrectAttempts: 12,
          difficultyScore: 0.8,
          studentIds: ['student1', 'student2'],
        ),
        WordDifficulty(
          word: 'Innovation',
          definition: 'The action or process of introducing new ideas or methods',
          totalAttempts: 12,
          incorrectAttempts: 9,
          difficultyScore: 0.75,
          studentIds: ['student1', 'student2'],
        ),
        WordDifficulty(
          word: 'Empirical',
          definition: 'Based on observation or experience rather than theory',
          totalAttempts: 8,
          incorrectAttempts: 7,
          difficultyScore: 0.875,
          studentIds: ['student2'],
        ),
      ],
      classAverageAccuracy: 0.81,
      totalGamesPlayed: 60,
      lastUpdated: DateTime.now(),
    );

    _classAnalytics['class1'] = classAnalytics;

    // Add some mock alerts
    _alerts.addAll([
      PerformanceAlert(
        alertId: 'alert_1',
        studentId: 'student2',
        studentName: 'Bob Smith',
        type: AlertType.strugglingWord,
        message: 'Failed the same level 3 times (5 wrong answers)',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      PerformanceAlert(
        alertId: 'alert_2',
        studentId: 'student2',
        studentName: 'Bob Smith',
        type: AlertType.inactivity,
        message: 'Student has not been active for 3 days',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ]);
  }
}