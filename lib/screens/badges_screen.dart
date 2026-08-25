import 'package:flutter/material.dart' hide Badge;
import '../models/gamification.dart';
import '../services/gamification_service.dart';

class BadgesScreen extends StatefulWidget {
  final String studentId;

  const BadgesScreen({super.key, required this.studentId});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  final GamificationService _gamificationService = GamificationService();

  late final PlayerProgress _progress =
      _gamificationService.getOrCreatePlayerProgress(
    widget.studentId,
    'Scholar',
  );

  bool _isBadgeUnlocked(Badge badge) {
    return _progress.badges.any((b) => b.id == badge.id);
  }

  @override
  Widget build(BuildContext context) {
    final allBadges = BadgeDefinitions.getAllBadges();
    final unlockedCount =
        allBadges.where((b) => _isBadgeUnlocked(b)).length;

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
          'BADGES & ACHIEVEMENTS',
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
            _buildSummaryHeader(unlockedCount, allBadges.length),
            const SizedBox(height: 20),
            _buildBadgeSection(
              title: 'XP MILESTONES',
              icon: Icons.star,
              color: const Color(0xFFFFB703),
              badges: allBadges
                  .where((b) => b.type == BadgeType.xpMilestone)
                  .toList(),
            ),
            const SizedBox(height: 20),
            _buildBadgeSection(
              title: 'PERFORMANCE & STREAKS',
              icon: Icons.local_fire_department,
              color: const Color(0xFFFF0055),
              badges: allBadges
                  .where((b) =>
                      b.type == BadgeType.streak ||
                      b.type == BadgeType.speedMaster ||
                      b.type == BadgeType.perfectScore)
                  .toList(),
            ),
            const SizedBox(height: 20),
            _buildBadgeSection(
              title: 'QUARTER COMPLETION',
              icon: Icons.school,
              color: const Color(0xFF00E5FF),
              badges: allBadges
                  .where((b) => b.type == BadgeType.completion)
                  .toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(int unlocked, int total) {
    final double progressRatio = total > 0 ? unlocked / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF9D4EDD), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9D4EDD).withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Color(0xFFFFD700),
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BADGE COLLECTION',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$unlocked of $total Badges Unlocked (${(progressRatio * 100).toInt()}%)',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressRatio,
              minHeight: 10,
              backgroundColor: const Color(0xFF28305E),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF00E5FF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Badge> badges,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.78,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: badges.length,
          itemBuilder: (context, index) {
            final badge = badges[index];
            final unlocked = _isBadgeUnlocked(badge);
            return _buildBadgeCard(badge, unlocked);
          },
        ),
      ],
    );
  }

  Widget _buildBadgeCard(Badge badge, bool isUnlocked) {
    return GestureDetector(
      onTap: () => _showBadgeDetailsModal(badge, isUnlocked),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isUnlocked
              ? const Color(0xFF1B204A)
              : const Color(0xFF10132B).withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked
                ? const Color(0xFF00E5FF)
                : const Color(0xFF28305E),
            width: isUnlocked ? 1.5 : 1.0,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (badge.imagePath != null)
                  ColorFiltered(
                    colorFilter: isUnlocked
                        ? const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.dst,
                          )
                        : const ColorFilter.matrix(<double>[
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0,      0,      0,      0.4, 0,
                          ]),
                    child: Image.asset(
                      badge.imagePath!,
                      width: 58,
                      height: 58,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Text(
                          badge.icon,
                          style: TextStyle(
                            fontSize: 36,
                            color: isUnlocked ? null : Colors.grey,
                          ),
                        );
                      },
                    ),
                  )
                else
                  Text(
                    badge.icon,
                    style: TextStyle(
                      fontSize: 36,
                      color: isUnlocked ? null : Colors.grey,
                    ),
                  ),
                if (!isUnlocked)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.65),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white38, width: 1),
                    ),
                    child: const Icon(
                      Icons.lock,
                      color: Colors.white70,
                      size: 18,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isUnlocked ? Colors.white : Colors.white38,
                fontSize: 11,
                fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBadgeDetailsModal(Badge badge, bool isUnlocked) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151936),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  if (badge.imagePath != null)
                    ColorFiltered(
                      colorFilter: isUnlocked
                          ? const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.dst,
                            )
                          : const ColorFilter.matrix(<double>[
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0,      0,      0,      0.4, 0,
                            ]),
                      child: Image.asset(
                        badge.imagePath!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    )
                  else
                    Text(
                      badge.icon,
                      style: const TextStyle(fontSize: 64),
                    ),
                  if (!isUnlocked)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white54, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.lock,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                badge.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? const Color(0xFF00E5FF).withOpacity(0.2)
                      : Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isUnlocked
                        ? const Color(0xFF00E5FF)
                        : Colors.white24,
                  ),
                ),
                child: Text(
                  isUnlocked ? 'UNLOCKED' : 'LOCKED',
                  style: TextStyle(
                    color: isUnlocked ? const Color(0xFF00E5FF) : Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7209B7),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'CLOSE',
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
      },
    );
  }
}
