import 'package:flutter/material.dart';
import '../models/teacher_analytics.dart';
import '../services/teacher_analytics_service.dart';
import '../theme/dashboard_theme.dart';

class WordAnalyticsContent extends StatefulWidget {
  const WordAnalyticsContent({super.key});

  @override
  State<WordAnalyticsContent> createState() => _WordAnalyticsContentState();
}

class _WordAnalyticsContentState extends State<WordAnalyticsContent> {
  final TeacherAnalyticsService _analyticsService = TeacherAnalyticsService();
  List<WordDifficulty> _difficultWords = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _difficultWords = _analyticsService.getMostDifficultWords(limit: 20);
    });
  }

  // Summary stats
  int get _criticalCount => _difficultWords.where((w) => w.errorRate > 0.7).length;
  int get _moderateCount =>
      _difficultWords.where((w) => w.errorRate > 0.5 && w.errorRate <= 0.7).length;
  int get _healthyCount => _difficultWords.where((w) => w.errorRate <= 0.5).length;

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);

    return Container(
      padding: const EdgeInsets.only(right: 24.0, bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Word Analytics',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: t.text,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),

          // Summary chips row
          if (_difficultWords.isNotEmpty)
            Row(
              children: [
                _buildSummaryChip(
                  icon: Icons.local_fire_department_rounded,
                  label: '$_criticalCount Critical',
                  color: const Color(0xFFEF4444),
                ),
                const SizedBox(width: 12),
                _buildSummaryChip(
                  icon: Icons.warning_amber_rounded,
                  label: '$_moderateCount Moderate',
                  color: const Color(0xFFF59E0B),
                ),
                const SizedBox(width: 12),
                _buildSummaryChip(
                  icon: Icons.check_circle_rounded,
                  label: '$_healthyCount Healthy',
                  color: const Color(0xFF10B981),
                ),
              ],
            ),
          const SizedBox(height: 20),
          Expanded(
            child: _difficultWords.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_stories_rounded, size: 48, color: t.subtitle.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text('No word data available yet', style: TextStyle(color: t.subtitle)),
                      ],
                    ),
                  )
                : GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 400,
                      mainAxisExtent: 170,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _difficultWords.length,
                    itemBuilder: (context, index) {
                      return WordDifficultyCard(
                        word: _difficultWords[index],
                        rank: index + 1,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final t = DashboardTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(color: t.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class WordDifficultyCard extends StatelessWidget {
  final WordDifficulty word;
  final int rank;

  const WordDifficultyCard({super.key, required this.word, this.rank = 1});

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);
    final errorRate = word.errorRate * 100;

    final Color difficultyColor = errorRate > 70
        ? const Color(0xFFEF4444)
        : errorRate > 50
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981);

    final String difficultyLabel = errorRate > 70
        ? 'Critical'
        : errorRate > 50
            ? 'Moderate'
            : 'Healthy';

    final IconData difficultyIcon = errorRate > 70
        ? Icons.local_fire_department_rounded
        : errorRate > 50
            ? Icons.warning_amber_rounded
            : Icons.check_circle_rounded;

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: difficultyColor.withValues(alpha: 0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: t.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Rank badge (playful)
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: difficultyColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '#$rank',
                  style: TextStyle(color: difficultyColor, fontWeight: FontWeight.w900, fontSize: 11),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  word.word,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: t.text,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: difficultyColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: difficultyColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(difficultyIcon, color: difficultyColor, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      '${errorRate.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: difficultyColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(difficultyIcon, size: 11, color: difficultyColor),
              const SizedBox(width: 4),
              Text(
                difficultyLabel.toUpperCase(),
                style: TextStyle(
                  color: difficultyColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              word.definition,
              style: TextStyle(fontSize: 13, color: t.subtitle, height: 1.3),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 10),
          // Error rate bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: word.errorRate.clamp(0.0, 1.0),
              backgroundColor: t.progressTrack,
              color: difficultyColor,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: t.iconBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.people_rounded, size: 14, color: t.subtitle),
              ),
              const SizedBox(width: 6),
              Text(
                '${word.studentIds.length}',
                style: TextStyle(fontSize: 12, color: t.text, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: t.iconBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.bar_chart_rounded, size: 14, color: t.subtitle),
              ),
              const SizedBox(width: 6),
              Text(
                '${word.totalAttempts} attempts',
                style: TextStyle(fontSize: 12, color: t.subtitle, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
