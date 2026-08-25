import 'package:flutter/material.dart' hide Badge;
import '../models/gamification.dart';
import '../services/gamification_service.dart';

class _RankTier {
  final String name;
  final int xpRequired;
  final String imagePath;

  const _RankTier({
    required this.name,
    required this.xpRequired,
    required this.imagePath,
  });
}

const List<_RankTier> _rankTiers = [
  _RankTier(name: 'ROOKIE', xpRequired: 0, imagePath: 'assets/title/rookie.png'),
  _RankTier(
    name: 'APPRENTICE',
    xpRequired: 100,
    imagePath: 'assets/title/apprentice.png',
  ),
  _RankTier(
    name: 'SCHOLAR',
    xpRequired: 250,
    imagePath: 'assets/title/scholar.png',
  ),
  _RankTier(
    name: 'EXPERT',
    xpRequired: 500,
    imagePath: 'assets/title/expert.png',
  ),
  _RankTier(
    name: 'MASTER',
    xpRequired: 1000,
    imagePath: 'assets/title/master.png',
  ),
];

_RankTier _tierForXP(int xp) {
  _RankTier current = _rankTiers.first;
  for (final tier in _rankTiers) {
    if (xp >= tier.xpRequired) {
      current = tier;
    }
  }
  return current;
}

class RankScreen extends StatefulWidget {
  final String studentId;

  const RankScreen({super.key, required this.studentId});

  @override
  State<RankScreen> createState() => _RankScreenState();
}

class _RankScreenState extends State<RankScreen> {
  final GamificationService _gamificationService = GamificationService();

  late final PlayerProgress _progress =
      _gamificationService.getOrCreatePlayerProgress(
    widget.studentId,
    'Scholar',
  );

  List<LeaderboardEntry> _getLeaderboard() {
    final entries = _gamificationService.getLeaderboard().toList();
    final hasPlayer =
        entries.any((e) => e.studentId == widget.studentId);
    if (!hasPlayer) {
      entries.add(LeaderboardEntry(
        studentId: widget.studentId,
        studentName: _progress.studentName,
        totalXP: _progress.totalXP,
        level: _progress.level,
        accuracy: _progress.accuracy,
      ));
      entries.sort((a, b) => b.totalXP.compareTo(a.totalXP));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final int xp = _progress.totalXP;
    final _RankTier currentTier = _tierForXP(xp);
    final int currentIndex = _rankTiers.indexOf(currentTier);
    final bool isMaxRank = currentIndex == _rankTiers.length - 1;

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
          'RANKS',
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
            _buildCurrentRankCard(xp, currentTier, currentIndex, isMaxRank),
            const SizedBox(height: 18),
            _buildTiersLadder(xp, currentIndex),
            const SizedBox(height: 18),
            _buildLeaderboardSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentRankCard(
    int xp,
    _RankTier currentTier,
    int currentIndex,
    bool isMaxRank,
  ) {
    final _RankTier nextTier = isMaxRank
        ? currentTier
        : _rankTiers[currentIndex + 1];

    final int currentFloor = currentTier.xpRequired;
    final int nextThreshold = isMaxRank ? xp : nextTier.xpRequired;
    final double progress = isMaxRank
        ? 1.0
        : (xp - currentFloor) / (nextThreshold - currentFloor);
    final int xpToNext = isMaxRank ? 0 : nextThreshold - xp;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B204A), Color(0xFF151936)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFB703), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB703).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'CURRENT RANK',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 10),
          Image.asset(
            currentTier.imagePath,
            height: 64,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Text(
                currentTier.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Color(0xFFFFD700),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: const Color(0xFF1E2548),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isMaxRank
                ? 'MAX RANK REACHED! 🏆'
                : '$xpToNext XP TO ${nextTier.name}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTiersLadder(int xp, int currentIndex) {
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
            'RANK LADDER',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = _rankTiers.length - 1; i >= 0; i--)
            _buildTierRow(i, currentIndex, xp),
        ],
      ),
    );
  }

  Widget _buildTierRow(int index, int currentIndex, int xp) {
    final _RankTier tier = _rankTiers[index];
    final bool isCurrent = index == currentIndex;
    final bool isUnlocked = xp >= tier.xpRequired;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrent ? const Color(0xFF1B204A) : const Color(0xFF10132B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? const Color(0xFF00E5FF) : const Color(0xFF28305E),
          width: isCurrent ? 1.5 : 1.0,
        ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                  blurRadius: 8,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Icon(
            isUnlocked ? Icons.workspace_premium : Icons.lock,
            color: isUnlocked ? const Color(0xFFFFD700) : Colors.white38,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Image.asset(
              tier.imagePath,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Text(
                  tier.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${tier.xpRequired} XP',
            style: TextStyle(
              color: isUnlocked ? Colors.white54 : Colors.white38,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardSection() {
    final List<LeaderboardEntry> entries = _getLeaderboard();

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
            '🏆 LEADERBOARD',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No players yet. Play a game to enter the leaderboard!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ),
            )
          else
            for (int i = 0; i < entries.length; i++)
              _buildLeaderboardRow(i, entries[i]),
        ],
      ),
    );
  }

  Widget _buildLeaderboardRow(int index, LeaderboardEntry entry) {
    final bool isPlayer = entry.studentId == widget.studentId;
    final _RankTier tier = _tierForXP(entry.totalXP);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isPlayer ? const Color(0xFF1B204A) : const Color(0xFF10132B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPlayer ? const Color(0xFFFFB703) : const Color(0xFF28305E),
          width: isPlayer ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: index < 3 ? const Color(0xFFFFD700) : Colors.white54,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPlayer ? '${entry.studentName} (YOU)' : entry.studentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isPlayer ? const Color(0xFF00E5FF) : Colors.white,
                    fontSize: 14,
                    fontWeight:
                        isPlayer ? FontWeight.w900 : FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tier.name} • Level ${entry.level}',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.totalXP} XP',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
