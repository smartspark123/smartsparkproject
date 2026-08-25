import '../models/gamification.dart';
import '../models/vocabulary.dart';

class GamificationService {
  // Mock storage for player progress
  static final Map<String, PlayerProgress> _playerProgress = {};
  
  // Mock leaderboard data
  static List<LeaderboardEntry> _leaderboard = [];

  PlayerProgress? getPlayerProgress(String studentId) {
    return _playerProgress[studentId];
  }

  PlayerProgress getOrCreatePlayerProgress(String studentId, String studentName) {
    if (!_playerProgress.containsKey(studentId)) {
      _playerProgress[studentId] = PlayerProgress(
        studentId: studentId,
        studentName: studentName,
      );
    }
    return _playerProgress[studentId]!;
  }

  void updatePlayerProgress(PlayerProgress progress) {
    _playerProgress[progress.studentId] = progress;
    _updateLeaderboard();
  }

  void addXP(String studentId, int amount) {
    final progress = _playerProgress[studentId];
    if (progress != null) {
      progress.addXP(amount);
      _checkXPBadges(progress);
      _updateLeaderboard();
    }
  }

  int recordGameResult(
    String studentId,
    bool won,
    int correctAnswers,
    int totalAnswers,
  ) {
    final progress = _playerProgress[studentId];
    if (progress == null) return 0;

    progress.gamesPlayed++;
    if (won) progress.gamesWon++;
    progress.correctAnswers += correctAnswers;
    progress.totalAnswers += totalAnswers;
    
    // Award XP based on performance
    final xpEarned = (correctAnswers * 10) + (won ? 50 : 0);
    progress.addXP(xpEarned);
    
    // Check for performance badges
    _checkPerformanceBadges(progress, correctAnswers, totalAnswers, won);
    _updateLeaderboard();
    return xpEarned;
  }

  void _checkXPBadges(PlayerProgress progress) {
    final allBadges = BadgeDefinitions.getAllBadges();
    final xpBadges = allBadges.where((b) => b.type == BadgeType.xpMilestone);
    
    for (final badge in xpBadges) {
      if (progress.totalXP >= badge.requirement) {
        progress.addBadge(badge);
      }
    }
  }

  void _checkPerformanceBadges(
    PlayerProgress progress,
    int correctAnswers,
    int totalAnswers,
    bool won,
  ) {
    final allBadges = BadgeDefinitions.getAllBadges();
    
    // Check perfect score
    if (correctAnswers == totalAnswers && totalAnswers > 0) {
      final perfectBadge = allBadges.firstWhere(
        (b) => b.id == 'perfect_score',
        orElse: () => allBadges[0],
      );
      progress.addBadge(perfectBadge);
    }
  }

  void checkStreakBadge(String studentId, int streak) {
    final progress = _playerProgress[studentId];
    if (progress != null) {
      final allBadges = BadgeDefinitions.getAllBadges();
      
      if (streak >= 5) {
        final badge = allBadges.firstWhere(
          (b) => b.id == 'streak_5',
          orElse: () => allBadges[0],
        );
        progress.addBadge(badge);
      }
      
      if (streak >= 10) {
        final badge = allBadges.firstWhere(
          (b) => b.id == 'streak_10',
          orElse: () => allBadges[0],
        );
        progress.addBadge(badge);
      }
    }
  }

  void checkCompletionBadge(String studentId, Quarter quarter) {
    final progress = _playerProgress[studentId];
    if (progress != null) {
      final allBadges = BadgeDefinitions.getAllBadges();
      
      final badgeId = 'complete_q${quarter.index + 1}';
      final badge = allBadges.firstWhere(
        (b) => b.id == badgeId,
        orElse: () => allBadges[0],
      );
      progress.addBadge(badge);
      
      // Check if all quarters completed
      final completionBadges = progress.badges.where(
        (b) => b.type == BadgeType.completion && b.id.startsWith('complete_q'),
      );
      
      if (completionBadges.length >= 4) {
        final masterBadge = allBadges.firstWhere(
          (b) => b.id == 'complete_all',
          orElse: () => allBadges[0],
        );
        progress.addBadge(masterBadge);
      }
    }
  }

  void checkCertificate(String studentId, GameType gameType, Quarter quarter) {
    final progress = _playerProgress[studentId];
    if (progress != null) {
      // Term mapping: Q1 -> Term 1, Q2 -> Term 2, Q3 & Q4 -> Term 3
      final term = quarter == Quarter.quarter1
          ? 1
          : quarter == Quarter.quarter2
              ? 2
              : 3;

      // Term 3 covers Quarters 3 AND 4, so require both to be completed
      if (term == 3) {
        final hasQ3 = progress.badges.any((b) => b.id == 'complete_q3');
        final hasQ4 = progress.badges.any((b) => b.id == 'complete_q4');
        if (!(hasQ3 && hasQ4)) return;
      }

      final certificate = CertificateDefinitions.getCertificateFor(gameType, term);
      progress.addCertificate(certificate);
    }
  }

  void checkLevelAwards(String studentId) {
    final progress = _playerProgress[studentId];
    if (progress != null) {
      final awards = AwardDefinitions.getAwardsForLevel(progress.level);
      for (final award in awards) {
        progress.addAward(award);
      }
    }
  }

  List<LeaderboardEntry> getLeaderboard({int limit = 10}) {
    return _leaderboard.take(limit).toList();
  }

  static void _updateLeaderboard() {
    _leaderboard = _playerProgress.values
        .map((p) => LeaderboardEntry(
              studentId: p.studentId,
              studentName: p.studentName,
              totalXP: p.totalXP,
              level: p.level,
              accuracy: p.accuracy,
            ))
        .toList()
      ..sort((a, b) => b.totalXP.compareTo(a.totalXP));
  }

  // Mock data initialization
  static void initializeMockData() {
    // Add some mock students to leaderboard
    _playerProgress['student1'] = PlayerProgress(
      studentId: 'student1',
      studentName: 'Alice Johnson',
      totalXP: 2500,
      level: 5,
      gamesPlayed: 20,
      gamesWon: 15,
      correctAnswers: 85,
      totalAnswers: 100,
    );
    
    _playerProgress['student2'] = PlayerProgress(
      studentId: 'student2',
      studentName: 'Bob Smith',
      totalXP: 1800,
      level: 4,
      gamesPlayed: 15,
      gamesWon: 10,
      correctAnswers: 70,
      totalAnswers: 90,
    );
    
    _playerProgress['student3'] = PlayerProgress(
      studentId: 'student3',
      studentName: 'Carol Williams',
      totalXP: 3200,
      level: 6,
      gamesPlayed: 25,
      gamesWon: 20,
      correctAnswers: 95,
      totalAnswers: 110,
    );
    
    _updateLeaderboard();
  }
}
