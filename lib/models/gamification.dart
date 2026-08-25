class PlayerProgress {
  final String studentId;
  final String studentName;
  int totalXP;
  int level;
  List<Badge> badges;
  List<Award> awards;
  List<Certificate> certificates;
  int gamesPlayed;
  int gamesWon;
  int correctAnswers;
  int totalAnswers;

  PlayerProgress({
    required this.studentId,
    required this.studentName,
    this.totalXP = 0,
    this.level = 1,
    List<Badge>? badges,
    List<Award>? awards,
    List<Certificate>? certificates,
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.correctAnswers = 0,
    this.totalAnswers = 0,
  })  : badges = badges ?? [],
        awards = awards ?? [],
        certificates = certificates ?? [];

  double get accuracy => totalAnswers > 0 ? correctAnswers / totalAnswers : 0.0;
  double get winRate => gamesPlayed > 0 ? gamesWon / gamesPlayed : 0.0;

  String get rankTitle {
    if (totalXP >= 1000) return 'MASTER';
    if (totalXP >= 500) return 'EXPERT';
    if (totalXP >= 250) return 'SCHOLAR';
    if (totalXP >= 100) return 'APPRENTICE';
    return 'ROOKIE';
  }

  String get rankTitleImagePath {
    switch (rankTitle) {
      case 'MASTER':
        return 'assets/title/master.png';
      case 'EXPERT':
        return 'assets/title/expert.png';
      case 'SCHOLAR':
        return 'assets/title/scholar.png';
      case 'APPRENTICE':
        return 'assets/title/apprentice.png';
      case 'ROOKIE':
      default:
        return 'assets/title/rookie.png';
    }
  }

  int get xpToNextLevel {
    return level * 100; // Simple progression: level * 100 XP needed
  }

  bool canLevelUp() {
    return totalXP >= xpToNextLevel;
  }

  void levelUp() {
    if (canLevelUp()) {
      totalXP -= xpToNextLevel;
      level++;
    }
  }

  void addXP(int amount) {
    totalXP += amount;
    while (canLevelUp()) {
      levelUp();
    }
  }

  void addBadge(Badge badge) {
    if (!badges.any((b) => b.id == badge.id)) {
      badges.add(badge);
    }
  }

  void addAward(Award award) {
    if (!awards.any((a) => a.id == award.id)) {
      awards.add(award);
    }
  }

  void addCertificate(Certificate certificate) {
    if (!certificates.any((c) => c.id == certificate.id)) {
      certificates.add(certificate);
    }
  }

  bool hasCertificate(String certificateId) {
    return certificates.any((c) => c.id == certificateId);
  }

  PlayerProgress copyWith({
    String? studentId,
    String? studentName,
    int? totalXP,
    int? level,
    List<Badge>? badges,
    List<Award>? awards,
    List<Certificate>? certificates,
    int? gamesPlayed,
    int? gamesWon,
    int? correctAnswers,
    int? totalAnswers,
  }) {
    return PlayerProgress(
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      totalXP: totalXP ?? this.totalXP,
      level: level ?? this.level,
      badges: badges ?? this.badges,
      awards: awards ?? this.awards,
      certificates: certificates ?? this.certificates,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      gamesWon: gamesWon ?? this.gamesWon,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalAnswers: totalAnswers ?? this.totalAnswers,
    );
  }
}

class Badge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String? imagePath;
  final int requirement; // XP or achievement requirement
  final BadgeType type;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.imagePath,
    required this.requirement,
    required this.type,
  });
}

enum BadgeType {
  xpMilestone,
  perfectScore,
  speedMaster,
  streak,
  completion,
}

class Award {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime earnedDate;
  final int levelAchieved;

  Award({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.levelAchieved,
    DateTime? earnedDate,
  }) : earnedDate = earnedDate ?? DateTime.now();
}

class LeaderboardEntry {
  final String studentId;
  final String studentName;
  final int totalXP;
  final int level;
  final double accuracy;

  LeaderboardEntry({
    required this.studentId,
    required this.studentName,
    required this.totalXP,
    required this.level,
    required this.accuracy,
  });
}

// Predefined badges
class BadgeDefinitions {
  static List<Badge> getAllBadges() {
    return [
      // XP Milestone Badges
      Badge(
        id: 'xp_100',
        name: 'Novice',
        description: 'Earn 100 XP',
        icon: '🌟',
        imagePath: 'assets/badges/novice_100xp.png',
        requirement: 100,
        type: BadgeType.xpMilestone,
      ),
      Badge(
        id: 'xp_500',
        name: 'Apprentice',
        description: 'Earn 500 XP',
        icon: '⭐',
        imagePath: 'assets/badges/apprentice_500xp.png',
        requirement: 500,
        type: BadgeType.xpMilestone,
      ),
      Badge(
        id: 'xp_1000',
        name: 'Expert',
        description: 'Earn 1000 XP',
        icon: '🌟',
        imagePath: 'assets/badges/expert_1000xp.png',
        requirement: 1000,
        type: BadgeType.xpMilestone,
      ),
      Badge(
        id: 'xp_5000',
        name: 'Master',
        description: 'Earn 5000 XP',
        icon: '👑',
        imagePath: 'assets/badges/master_5000xp.png',
        requirement: 5000,
        type: BadgeType.xpMilestone,
      ),
      
      // Performance Badges
      Badge(
        id: 'perfect_score',
        name: 'Perfect Score',
        description: 'Complete a game with 100% accuracy',
        icon: '🎯',
        imagePath: 'assets/badges/hot_streak.png',
        requirement: 100,
        type: BadgeType.perfectScore,
      ),
      Badge(
        id: 'speed_master',
        name: 'Speed Master',
        description: 'Complete a game in under 30 seconds',
        icon: '⚡',
        imagePath: 'assets/badges/speed_master.png',
        requirement: 30,
        type: BadgeType.speedMaster,
      ),
      Badge(
        id: 'streak_5',
        name: 'Hot Streak',
        description: 'Get 5 correct answers in a row',
        icon: '🔥',
        imagePath: 'assets/badges/hot_streak.png',
        requirement: 5,
        type: BadgeType.streak,
      ),
      Badge(
        id: 'streak_10',
        name: 'On Fire',
        description: 'Get 10 correct answers in a row',
        icon: '💥',
        imagePath: 'assets/badges/on_fire.png',
        requirement: 10,
        type: BadgeType.streak,
      ),
      
      // Completion Badges
      Badge(
        id: 'complete_q1',
        name: 'Quarter 1 Complete',
        description: 'Complete all Quarter 1 words',
        icon: '📚',
        imagePath: 'assets/badges/quarter1_complete.png',
        requirement: 1,
        type: BadgeType.completion,
      ),
      Badge(
        id: 'complete_q2',
        name: 'Quarter 2 Complete',
        description: 'Complete all Quarter 2 words',
        icon: '📖',
        imagePath: 'assets/badges/quarter2_complete.png',
        requirement: 2,
        type: BadgeType.completion,
      ),
      Badge(
        id: 'complete_q3',
        name: 'Quarter 3 Complete',
        description: 'Complete all Quarter 3 words',
        icon: '📕',
        imagePath: 'assets/badges/quarter3_complete.png',
        requirement: 3,
        type: BadgeType.completion,
      ),
      Badge(
        id: 'complete_q4',
        name: 'Quarter 4 Complete',
        description: 'Complete all Quarter 4 words',
        icon: '📗',
        imagePath: 'assets/badges/quarter4_complete.png',
        requirement: 4,
        type: BadgeType.completion,
      ),
      Badge(
        id: 'complete_all',
        name: 'Vocabulary Master',
        description: 'Complete all quarters',
        icon: '🏆',
        imagePath: 'assets/badges/vocabulary_master.png',
        requirement: 5,
        type: BadgeType.completion,
      ),
    ];
  }
}

// Award definitions
class AwardDefinitions {
  static List<Award> getAwardsForLevel(int level) {
    List<Award> awards = [];
    
    if (level >= 1) {
      awards.add(Award(
        id: 'level_1',
        title: 'Level 1 Achievement',
        description: 'Reached Level 1',
        imageUrl: 'assets/awards/level1.png',
        levelAchieved: 1,
      ));
    }
    
    if (level >= 5) {
      awards.add(Award(
        id: 'level_5',
        title: 'Level 5 Achievement',
        description: 'Reached Level 5',
        imageUrl: 'assets/awards/level5.png',
        levelAchieved: 5,
      ));
    }
    
    if (level >= 10) {
      awards.add(Award(
        id: 'level_10',
        title: 'Level 10 Achievement',
        description: 'Reached Level 10',
        imageUrl: 'assets/awards/level10.png',
        levelAchieved: 10,
      ));
    }
    
    return awards;
  }
}

enum GameType {
  memoryMatch,
  wordScramble,
}

class Certificate {
  final String id;
  final GameType gameType;
  final int term;
  final String title;
  final String description;
  final String imagePath;
  final DateTime earnedDate;

  Certificate({
    required this.id,
    required this.gameType,
    required this.term,
    required this.title,
    required this.description,
    required this.imagePath,
    DateTime? earnedDate,
  }) : earnedDate = earnedDate ?? DateTime.now();

  String get categoryName =>
      gameType == GameType.memoryMatch ? 'MEMORY MATCH' : 'WORD SCRAMBLE';

  String get termLabel => 'Term $term';
}

// Certificate definitions (one PNG per game type per term)
class CertificateDefinitions {
  static List<Certificate> getAllCertificates() {
    return [
      // Memory Match certificates
      Certificate(
        id: 'mm_term1',
        gameType: GameType.memoryMatch,
        term: 1,
        title: 'Memory Match Term 1',
        description: 'Completed Quarter 1 vocabulary',
        imagePath: 'assets/certificates/MEMORY MATCH TERM 1.png',
      ),
      Certificate(
        id: 'mm_term2',
        gameType: GameType.memoryMatch,
        term: 2,
        title: 'Memory Match Term 2',
        description: 'Completed Quarter 2 vocabulary',
        imagePath: 'assets/certificates/MEMORY MATCH TERM 2.png',
      ),
      Certificate(
        id: 'mm_term3',
        gameType: GameType.memoryMatch,
        term: 3,
        title: 'Memory Match Term 3',
        description: 'Completed Quarters 3 and 4 vocabulary',
        imagePath: 'assets/certificates/MEMORY MATCH TERM 3.png',
      ),
      // Word Scramble certificates
      Certificate(
        id: 'ws_term1',
        gameType: GameType.wordScramble,
        term: 1,
        title: 'Word Scramble Term 1',
        description: 'Completed Quarter 1 vocabulary',
        imagePath: 'assets/certificates/WORD SCRAMBLE TERM 1.png',
      ),
      Certificate(
        id: 'ws_term2',
        gameType: GameType.wordScramble,
        term: 2,
        title: 'Word Scramble Term 2',
        description: 'Completed Quarter 2 vocabulary',
        imagePath: 'assets/certificates/WORD SCRAMBLE TERM 2.png',
      ),
      Certificate(
        id: 'ws_term3',
        gameType: GameType.wordScramble,
        term: 3,
        title: 'Word Scramble Term 3',
        description: 'Completed Quarters 3 and 4 vocabulary',
        imagePath: 'assets/certificates/WORD SCRAMBLE TERM 3.png',
      ),
    ];
  }

  static Certificate getCertificateFor(GameType gameType, int term) {
    return getAllCertificates().firstWhere(
      (c) => c.gameType == gameType && c.term == term,
      orElse: () => getAllCertificates()[0],
    );
  }

  static List<Certificate> getCertificatesForGameType(GameType gameType) {
    return getAllCertificates()
        .where((c) => c.gameType == gameType)
        .toList()
      ..sort((a, b) => a.term.compareTo(b.term));
  }
}
