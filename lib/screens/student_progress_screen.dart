import 'package:flutter/material.dart';
import '../models/teacher_analytics.dart';
import '../services/teacher_analytics_service.dart';
import '../theme/dashboard_theme.dart';

class StudentProgressContent extends StatefulWidget {
  final Function(StudentPerformance) onStudentTap;

  const StudentProgressContent({super.key, required this.onStudentTap});

  @override
  State<StudentProgressContent> createState() => _StudentProgressContentState();
}

class _StudentProgressContentState extends State<StudentProgressContent> {
  final TeacherAnalyticsService _analyticsService = TeacherAnalyticsService();
  ClassAnalytics? _classAnalytics;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _classAnalytics = _analyticsService.getClassAnalytics('class1');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);
    final students = _classAnalytics?.students ?? [];

    return Container(
      padding: const EdgeInsets.only(right: 24.0, bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Student Progress',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: t.text,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: students.isEmpty
                ? Center(child: Text('No student data available', style: TextStyle(color: t.subtitle)))
                : GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 400,
                      mainAxisExtent: 100,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return StudentProgressCard(
                        student: student,
                        onTap: () => widget.onStudentTap(student),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class StudentDetailsContent extends StatefulWidget {
  final StudentPerformance student;
  final VoidCallback onBack;

  const StudentDetailsContent({super.key, required this.student, required this.onBack});

  @override
  State<StudentDetailsContent> createState() => _StudentDetailsContentState();
}

class _StudentDetailsContentState extends State<StudentDetailsContent> {
  final TeacherAnalyticsService _analyticsService = TeacherAnalyticsService();
  late StudentPerformance _student;

  @override
  void initState() {
    super.initState();
    _student = widget.student;
  }

  void _reload() {
    final refreshed = _analyticsService.getStudentPerformance(widget.student.studentId);
    if (refreshed != null) {
      setState(() {
        _student = refreshed;
      });
    }
  }

  void _showInterventionDialog(DashboardTheme t) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: t.surface,
        title: Text('Log Intervention - ${_student.studentName}', style: TextStyle(color: t.text)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: TextStyle(color: t.text),
          decoration: InputDecoration(
            hintText: 'e.g. Reviewed words with flashcards',
            hintStyle: TextStyle(color: t.subtitle),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: t.divider)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: t.accent)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: t.subtitle)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: t.accent),
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              _analyticsService.logIntervention(_student.studentId, controller.text.trim());
              _reload();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Intervention recorded'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);

    return Container(
      padding: const EdgeInsets.only(right: 24.0, bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('back_button'),
                icon: Icon(Icons.arrow_back_rounded, color: t.subtitle),
                onPressed: widget.onBack,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 16),
              Text(
                _student.studentName,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _student.isStruggling
                      ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                      : const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _student.isStruggling
                        ? const Color(0xFFEF4444).withValues(alpha: 0.3)
                        : const Color(0xFF10B981).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _student.isStruggling ? Icons.warning_rounded : Icons.verified_rounded,
                      size: 14,
                      color: _student.isStruggling ? const Color(0xFFF87171) : const Color(0xFF34D399),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _student.isStruggling ? 'Needs Help' : 'On Track',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _student.isStruggling ? const Color(0xFFF87171) : const Color(0xFF34D399),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showInterventionDialog(t),
                icon: const Icon(Icons.assignment_turned_in_rounded, size: 20),
                label: const Text('Log Intervention'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.accent.withValues(alpha: 0.2),
                  foregroundColor: const Color(0xFF818CF8),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: t.shadow,
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: DetailRow('LRN', _student.lrn, icon: Icons.badge_rounded, iconColor: const Color(0xFF8B5CF6))),
                        Expanded(child: DetailRow('Level', '${_student.level}', icon: Icons.trending_up_rounded, iconColor: const Color(0xFF10B981))),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: DetailRow('Total XP', '${_student.totalXP}', icon: Icons.star_rounded, iconColor: const Color(0xFFF59E0B))),
                        Expanded(child: DetailRow('Accuracy', '${(_student.accuracy * 100).toStringAsFixed(0)}%', icon: Icons.track_changes_rounded, iconColor: const Color(0xFF3B82F6))),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: DetailRow('Games Played', '${_student.gamesPlayed}', icon: Icons.videogame_asset_rounded, iconColor: const Color(0xFFEC4899))),
                        Expanded(child: DetailRow('Games Won', '${_student.gamesWon}', icon: Icons.emoji_events_rounded, iconColor: const Color(0xFFEAB308))),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: DetailRow('Current Quarter', 'Q${_student.currentQuarter.index + 1}', icon: Icons.calendar_month_rounded, iconColor: const Color(0xFF6366F1))),
                        Expanded(child: DetailRow('Quarter Completion', '${(_student.currentQuarterCompletion * 100).toStringAsFixed(0)}%', icon: Icons.pie_chart_rounded, iconColor: const Color(0xFF14B8A6))),
                      ],
                    ),

                    const SizedBox(height: 24),
                    Divider(color: t.divider),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Icon(Icons.timeline_rounded, color: t.accent, size: 20),
                        const SizedBox(width: 8),
                        Text('Quarter Progress', style: TextStyle(fontWeight: FontWeight.w900, color: t.text, fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ..._student.quarterProgress.map((qp) {
                      final pct = (qp.completionRate * 100).toInt();
                      final Color qColor = pct >= 75
                          ? const Color(0xFF10B981)
                          : pct >= 40
                              ? const Color(0xFFF59E0B)
                              : t.accent;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: t.sessionBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: t.divider),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: qColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Q${qp.quarter.index + 1}',
                                style: TextStyle(color: qColor, fontWeight: FontWeight.w900, fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: qp.completionRate,
                                  backgroundColor: t.progressTrack,
                                  color: qColor,
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 44,
                              child: Text(
                                '$pct%',
                                style: TextStyle(color: qColor, fontWeight: FontWeight.bold, fontSize: 13),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    if (_student.strugglingWords.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded, color: Color(0xFFEF4444), size: 20),
                          const SizedBox(width: 8),
                          Text('Struggling Words (${_student.strugglingWords.length})', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFEF4444), fontSize: 18)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _student.strugglingWords.map((word) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                          ),
                          child: Text(word, style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600)),
                        )).toList(),
                      ),
                    ],

                    if (_student.badgesEarned.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.military_tech_rounded, color: Color(0xFFF59E0B), size: 20),
                          const SizedBox(width: 8),
                          Text('Badges Earned (${_student.badgesEarned.length})', style: TextStyle(fontWeight: FontWeight.w900, color: t.text, fontSize: 18)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _student.badgesEarned.map((badge) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.military_tech_rounded, size: 16, color: Color(0xFFFCD34D)),
                                const SizedBox(width: 4),
                                Text(badge, style: const TextStyle(color: Color(0xFFFCD34D), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    if (_student.gameSessions.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Icon(Icons.sports_esports_rounded, color: t.accent, size: 20),
                          const SizedBox(width: 8),
                          Text('Recent Game Sessions', style: TextStyle(fontWeight: FontWeight.w900, color: t.text, fontSize: 18)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._student.gameSessions.take(3).map((session) => SessionItem(session: session)),
                    ],

                    if (_student.interventions.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Row(
                        children: [
                          Icon(Icons.volunteer_activism_rounded, color: Color(0xFF3B82F6), size: 20),
                          SizedBox(width: 8),
                          Text('Intervention Records', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF3B82F6), fontSize: 18)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._student.interventions.map((intervention) => Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.assignment_turned_in_rounded, size: 20, color: Color(0xFF60A5FA)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(intervention.notes, style: TextStyle(fontSize: 14, color: t.text)),
                                  const SizedBox(height: 4),
                                  Text(_timeAgo(intervention.date), style: TextStyle(fontSize: 12, color: t.subtitle)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _timeAgo(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

class StudentProgressCard extends StatelessWidget {
  final StudentPerformance student;
  final VoidCallback onTap;

  const StudentProgressCard({
    super.key,
    required this.student,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);
    final scorePct = (student.accuracy * 100).toInt();
    final Color scoreColor = scorePct >= 80
        ? const Color(0xFF10B981) // Emerald
        : scorePct >= 50
            ? const Color(0xFFF59E0B) // Amber
            : const Color(0xFFEF4444); // Red

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: t.codeBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: t.shadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scoreColor.withValues(alpha: 0.5), width: 2),
              ),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: scoreColor.withValues(alpha: 0.15),
                child: Text(
                  student.studentName.isNotEmpty ? student.studentName[0] : 'S',
                  style: TextStyle(color: scoreColor, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    student.studentName,
                    style: TextStyle(color: t.text, fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.iconBackground,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Lvl ${student.level}',
                          style: TextStyle(color: t.subtitle, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: student.accuracy,
                            backgroundColor: t.progressTrack,
                            color: scoreColor,
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$scorePct%',
                        style: TextStyle(color: scoreColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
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

class SessionItem extends StatelessWidget {
  final GameSession session;

  const SessionItem({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);
    final passed = session.accuracy >= 0.6;
    final color = passed ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.sessionBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 24,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${session.gameTypeLabel} • Q${session.quarter.index + 1} • ${(session.accuracy * 100).toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
                ),
                if (session.wrongWords.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Wrong: ${session.wrongWords.join(', ')}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFFFCA5A5)),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  _timeAgo(session.playedAt),
                  style: TextStyle(fontSize: 12, color: t.subtitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  const DetailRow(this.label, this.value, {super.key, this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.iconBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.divider),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (iconColor ?? t.accent).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor ?? t.accent, size: 20),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: t.subtitle, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(color: t.text, fontWeight: FontWeight.w900, fontSize: 18)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
