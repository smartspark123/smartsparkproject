import 'package:flutter/material.dart' hide Badge;
import '../models/gamification.dart';
import '../models/vocabulary.dart';
import '../services/gamification_service.dart';
import '../services/auth_service.dart';
import 'badges_screen.dart';
import 'certificate_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String studentId;

  const ProfileScreen({super.key, required this.studentId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GamificationService _gamificationService = GamificationService();

  late final PlayerProgress _progress =
      _gamificationService.getOrCreatePlayerProgress(
    widget.studentId,
    'Scholar',
  );

  @override
  Widget build(BuildContext context) {
    final int accuracy = (_progress.accuracy * 100).round();
    final int winRate = (_progress.winRate * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0B24),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'MY PROFILE',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('bg1.jpg'),
            fit: BoxFit.cover,
            opacity: 0.35,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 18),
            _buildStatsGrid(accuracy, winRate),
            const SizedBox(height: 18),
            _buildProgressCard(),
            const SizedBox(height: 18),
            _buildDetailedStats(),
            const SizedBox(height: 18),
            _buildCollectionPreview(),
            const SizedBox(height: 18),
            _buildSettings(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B204A), Color(0xFF151936)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF9D4EDD), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9D4EDD).withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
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
              radius: 32,
              backgroundColor: Color(0xFF151936),
              child: Icon(Icons.school, color: Colors.white, size: 32),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _progress.studentName.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Image.asset(
            _progress.rankTitleImagePath,
            height: 44,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Text(
                _progress.rankTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Color(0xFFFFD700),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(int accuracy, int winRate) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.05,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        switch (index) {
          case 0:
            return _buildStatCell(
              icon: Icons.stars,
              label: 'TOTAL XP',
              value: '${_progress.totalXP}',
              color: const Color(0xFFFFD700),
            );
          case 1:
            return _buildStatCell(
              icon: Icons.emoji_events,
              label: 'LEVEL',
              value: '${_progress.level}',
              color: const Color(0xFF00E5FF),
            );
          case 2:
            return _buildStatCell(
              icon: Icons.videogame_asset,
              label: 'GAMES',
              value: '${_progress.gamesPlayed}',
              color: const Color(0xFFB5179E),
            );
          case 3:
            return _buildStatCell(
              icon: Icons.check_circle,
              label: 'WON',
              value: '${_progress.gamesWon}',
              color: const Color(0xFF4ADE80),
            );
          case 4:
            return _buildStatCell(
              icon: Icons.track_changes,
              label: 'ACCURACY',
              value: '$accuracy%',
              color: const Color(0xFFFFB703),
            );
          default:
            return _buildStatCell(
              icon: Icons.trending_up,
              label: 'WIN RATE',
              value: '$winRate%',
              color: const Color(0xFFFF0055),
            );
        }
      },
    );
  }

  Widget _buildStatCell({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final int xpInLevel = _progress.totalXP % 100;
    const int xpNeeded = 100;
    final double progressRatio = xpInLevel / xpNeeded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'LEVEL PROGRESS',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progressRatio,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF1E2548),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF00E5FF),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$xpInLevel/$xpNeeded XP',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedStats() {
    final int memoryCount = _progress.certificates
        .where((c) => c.gameType == GameType.memoryMatch)
        .length;
    final int scrambleCount = _progress.certificates
        .where((c) => c.gameType == GameType.wordScramble)
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DETAILED STATS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildGameStat(
                  icon: Icons.extension,
                  label: 'MEMORY MATCH',
                  count: memoryCount,
                  max: 3,
                  color: const Color(0xFF00E5FF),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildGameStat(
                  icon: Icons.abc,
                  label: 'WORD SCRAMBLE',
                  count: scrambleCount,
                  max: 3,
                  color: const Color(0xFFB5179E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'QUARTER MASTERY',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < 4; i++) _buildQuarterRow(i),
        ],
      ),
    );
  }

  Widget _buildGameStat({
    required IconData icon,
    required String label,
    required int count,
    required int max,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B204A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            '$count/$max',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuarterRow(int index) {
    const List<Quarter> quarters = [
      Quarter.quarter1,
      Quarter.quarter2,
      Quarter.quarter3,
      Quarter.quarter4,
    ];
    const List<String> names = [
      'QUARTER 1 - BASIC VOCABULARY',
      'QUARTER 2 - CONTEXT & SYNONYMS',
      'QUARTER 3 - ANTONYMS & MEANINGS',
      'QUARTER 4 - ACADEMIC WORDS',
    ];

    final bool completed = _progress.badges
        .any((b) => b.id == 'complete_q${index + 1}');
    final int wordCount = VocabularyContent.getWordsForQuarter(quarters[index]).length;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            completed ? Icons.check_circle : Icons.lock_clock,
            color: completed ? const Color(0xFF4ADE80) : Colors.white38,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              names[index],
              style: TextStyle(
                color: completed ? Colors.white : Colors.white54,
                fontSize: 12,
                fontWeight: completed ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            '$wordCount words',
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionPreview() {
    final int unlockedBadges = _progress.badges.length;
    final int certificates = _progress.certificates.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MY COLLECTION',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildCollectionButton(
                  icon: Icons.emoji_events,
                  label: '$unlockedBadges BADGES',
                  color: const Color(0xFFFFD700),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            BadgesScreen(studentId: widget.studentId),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildCollectionButton(
                  icon: Icons.workspace_premium,
                  label: '$certificates CERTIFICATES',
                  color: const Color(0xFF00E5FF),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CertificateScreen(studentId: widget.studentId),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1B204A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color, width: 1.2),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettings() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28305E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACCOUNT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.badge_outlined, color: Colors.white70),
            title: const Text(
              'Student ID',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            trailing: Text(
              widget.studentId,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(color: Color(0xFF28305E), height: 1),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.person_outline, color: Colors.white70),
            title: Text(
              'Role',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            trailing: Text(
              'STUDENT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD90429),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                final authService = AuthService();
                await authService.logout();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              icon: const Icon(Icons.logout, color: Colors.white, size: 18),
              label: const Text(
                'LOGOUT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
