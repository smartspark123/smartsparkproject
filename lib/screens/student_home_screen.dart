import 'package:flutter/material.dart' hide Badge;
import '../models/vocabulary.dart';
import '../models/gamification.dart';
import '../services/gamification_service.dart';
import '../services/daily_goal_service.dart';
import 'games/memory_match_screen.dart';
import 'games/word_scramble_screen.dart';
import 'certificate_screen.dart';
import 'badges_screen.dart';
import 'profile_screen.dart';
import 'rank_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _selectedIndex = 2;
  final GamificationService _gamificationService = GamificationService();
  final DailyGoalService _dailyGoalService = DailyGoalService();

  late final PlayerProgress _progress =
      _gamificationService.getOrCreatePlayerProgress('student1', 'Scholar');

  late Future<DailyGoalProgress> _dailyGoalFuture;

  @override
  void initState() {
    super.initState();
    _dailyGoalFuture = _dailyGoalService.getProgress();
  }

  void _refreshDailyGoal() {
    setState(() {
      _dailyGoalFuture = _dailyGoalService.getProgress();
    });
  }

  Future<void> _navigateToGame(
      BuildContext context, String gameType, Quarter quarter) async {
    if (gameType == 'memory') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MemoryMatchScreen(
            quarter: quarter,
            studentId: 'student1',
          ),
        ),
      );
    } else if (gameType == 'scramble') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WordScrambleScreen(
            quarter: quarter,
            studentId: 'student1',
          ),
        ),
      );
    }
    if (mounted) _refreshDailyGoal();
  }

  void _showGameSelection(BuildContext context, String gameType) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topRight,
          children: [
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF23254B).withOpacity(0.96),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF00E5FF), // Neon cyan border
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withOpacity(0.35),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'SELECT QUARTER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Color(0xFFFFC300), // Vibrant yellow
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose your learning path',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _QuarterDialogItem(
                    number: '1',
                    quarterLabel: 'QUARTER 1',
                    title: 'Basic Vocabulary',
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToGame(context, gameType, Quarter.quarter1);
                    },
                  ),
                  const SizedBox(height: 12),
                  _QuarterDialogItem(
                    number: '2',
                    quarterLabel: 'QUARTER 2',
                    title: 'Context Clues & Synonyms',
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB5179E), Color(0xFF7209B7)],
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToGame(context, gameType, Quarter.quarter2);
                    },
                  ),
                  const SizedBox(height: 12),
                  _QuarterDialogItem(
                    number: '3',
                    quarterLabel: 'QUARTER 3',
                    title: 'Antonyms & Meanings',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00B4D8), Color(0xFF0077B6)],
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToGame(context, gameType, Quarter.quarter3);
                    },
                  ),
                  const SizedBox(height: 12),
                  _QuarterDialogItem(
                    number: '4',
                    quarterLabel: 'QUARTER 4',
                    title: 'Academic Vocabulary',
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF3F37C9).withOpacity(0.6),
                        const Color(0xFF1D1B4B).withOpacity(0.8),
                      ],
                    ),
                    borderColor: const Color(0xFF4895EF),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToGame(context, gameType, Quarter.quarter4);
                    },
                  ),
                ],
              ),
            ),
            // Top Right Red Close Circle Button
            Positioned(
              top: -12,
              right: -12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD90429),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBadges(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BadgesScreen(studentId: 'student1'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('bg1.jpg'),
            fit: BoxFit.cover,
            opacity: 1.0, // Full opacity - original background color
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Top Header Bar
              _buildTopHeader(context),
              const SizedBox(height: 20),

              // Currently Active Section
              Center(
                child: Column(
                  children: [
                    const Text(
                      'CURRENTLY ACTIVE RANK',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                        color: Color(0xFFFFB703),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Image.asset(
                      _progress.rankTitleImagePath,
                      height: 88,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Text(
                          _progress.rankTitle,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: Colors.white,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Game Quest Cards Row (Memory Match & Word Scramble)
              Row(
                children: [
                  Expanded(
                    child: _buildQuestCard(
                      imagePath: 'assets/quests/quest_01.png',
                      onTap: () => _showGameSelection(context, 'memory'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuestCard(
                      imagePath: 'assets/quests/quest_02.png',
                      onTap: () => _showGameSelection(context, 'scramble'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Daily Goal Card
              _buildDailyGoalCard(),
              const SizedBox(height: 24),

              // Recent Achievements Section
              const Text(
                'RECENT ACHIEVEMENTS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 12),

              // Achievements Horizontal Row
              _buildRecentAchievements(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    ),

      // Arcade 3D Bottom Navigation Bar
      bottomNavigationBar: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF0D0B24),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              border: Border(
                top: BorderSide(color: Color(0xFF9D4EDD), width: 2.0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF7209B7),
                  blurRadius: 15,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.emoji_events, 'BADGES'),
                _buildNavItem(1, Icons.leaderboard, 'RANKS'),
                const SizedBox(width: 60), // Spacer for elevated central HOME button
                _buildNavItem(3, Icons.workspace_premium, 'CERTIFICATE'),
                _buildNavItem(4, Icons.person, 'ME'),
              ],
            ),
          ),
          // Elevated 3D Central HOME Button
          Positioned(
            top: -18,
            child: GestureDetector(
              onTap: () => setState(() => _selectedIndex = 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB5179E), Color(0xFF7209B7)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF5E17EB).withOpacity(0.8),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                        const BoxShadow(
                          color: Color(0xFF3C096C),
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.home_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'HOME',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Top Header with Level, Name, XP, Settings & Logout
  Widget _buildTopHeader(BuildContext context) {
    final int xpInLevel = _progress.totalXP % 100;
    const int xpNeeded = 100;
    final double progressRatio = xpInLevel / xpNeeded;

    return Row(
      children: [
        // Avatar + Level Circle
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFFB703), Color(0xFF7209B7)],
                ),
              ),
              child: const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFF151936),
                child: Icon(Icons.school, color: Colors.white, size: 20),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB703),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_progress.level}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),

        // Student Profile & XP Level Progress Bar
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _progress.studentName.toUpperCase(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progressRatio,
                        minHeight: 6,
                        backgroundColor: const Color(0xFF1E2548),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFB703)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$xpInLevel/$xpNeeded XP',
                    style: const TextStyle(fontSize: 10, color: Colors.white60, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),

        // XP Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF151936),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF38406E)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars, color: Color(0xFFFFD700), size: 14),
              const SizedBox(width: 4),
              Text(
                '${_progress.totalXP} XP',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Quest Card Widget using PNG Image Cards
  Widget _buildQuestCard({
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            imagePath,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // Daily Goal Card
  Widget _buildDailyGoalCard() {
    return FutureBuilder<DailyGoalProgress>(
      future: _dailyGoalFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF151936),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF28305E)),
            ),
            child: const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Color(0xFF00E5FF),
                ),
              ),
            ),
          );
        }

        final DailyGoalProgress goal = snapshot.data!;
        final int percentage = (goal.progressRatio * 100).round();
        final String subtitle = goal.isComplete
            ? 'Daily goal complete! Great job! 🏆'
            : '${goal.remainingXp} more XP to reach your target!';

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF151936),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF28305E)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Circular progress indicator
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 54,
                          height: 54,
                          child: CircularProgressIndicator(
                            value: goal.progressRatio,
                            strokeWidth: 6,
                            backgroundColor: const Color(0xFF1E2548),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF00E5FF),
                            ),
                          ),
                        ),
                        Text(
                          '$percentage%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daily Goal',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // CONTINUE LEARNING Button
              Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () => _showGameSelection(context, 'memory'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'CONTINUE LEARNING',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Recent Achievements (dynamic from player's earned badges)
  Widget _buildRecentAchievements() {
    final List<Badge> recentBadges =
        List.of(_progress.badges.reversed.take(3));

    if (recentBadges.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF151936),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF28305E)),
        ),
        child: const Column(
          children: [
            Icon(Icons.emoji_events_outlined, color: Colors.white38, size: 28),
            SizedBox(height: 8),
            Text(
              'No achievements yet. Play a game to earn your first badge!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        for (int i = 0; i < recentBadges.length; i++) ...[
          Expanded(child: _buildAchievementBadge(recentBadges[i])),
          if (i != recentBadges.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }

  Color _achievementColor(Badge badge) {
    switch (badge.type) {
      case BadgeType.xpMilestone:
        return const Color(0xFFFFB703);
      case BadgeType.streak:
        return const Color(0xFFFF0055);
      case BadgeType.speedMaster:
      case BadgeType.perfectScore:
        return const Color(0xFF00E5FF);
      case BadgeType.completion:
        return const Color(0xFFB5179E);
    }
  }

  // Achievement Badge item
  Widget _buildAchievementBadge(Badge badge) {
    final Color color = _achievementColor(badge);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: badge.imagePath != null
                ? Image.asset(
                    badge.imagePath!,
                    width: 30,
                    height: 30,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Text(badge.icon, style: const TextStyle(fontSize: 22));
                    },
                  )
                : Text(badge.icon, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(height: 10),
          Text(
            badge.name.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Nav Bar Item
  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        if (index == 0) {
          _showBadges(context);
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RankScreen(studentId: 'student1'),
            ),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const CertificateScreen(studentId: 'student1'),
            ),
          );
        } else if (index == 4) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const ProfileScreen(studentId: 'student1'),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                color: const Color(0xFF7209B7),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7209B7).withOpacity(0.5),
                    blurRadius: 8,
                  ),
                ],
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white54,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuarterDialogItem extends StatelessWidget {
  final String number;
  final String quarterLabel;
  final String title;
  final Gradient? gradient;
  final Color? borderColor;
  final VoidCallback onTap;

  const _QuarterDialogItem({
    required this.number,
    required this.quarterLabel,
    required this.title,
    this.gradient,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? const Color(0xFF282856) : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor ?? Colors.transparent,
            width: borderColor != null ? 1.5 : 0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Number Circle Container
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Quarter Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quarterLabel,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
