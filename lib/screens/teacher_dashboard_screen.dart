import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/teacher_analytics_service.dart';
import '../models/teacher_analytics.dart';
import '../models/vocabulary.dart';
import '../theme/dashboard_theme.dart';
import 'student_progress_screen.dart';
import 'word_analytics_screen.dart';
import 'export_report_screen.dart';
import 'add_student_dialog.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final TeacherAnalyticsService _analyticsService = TeacherAnalyticsService();
  final AuthService _authService = AuthService();
  ClassAnalytics? _classAnalytics;
  List<PerformanceAlert> _alerts = [];
  List<Map<String, dynamic>> _createdStudents = [];
  Timer? _liveTimer;

  // Selected Tab index: 0 = Dashboard, 1 = Prepare / Progress, 2 = Teach / Word Analytics, 3 = Assess / Export Report
  int _selectedTab = 0;
  StudentPerformance? _selectedStudent;
  String _selectedClass = 'Class A';
  String _selectedStrandFilter = 'All Strands';

  // Light / Dark mode toggle
  bool _isDarkMode = true;

  // --- Dynamic theme getters ---
  Color get _bgGradientTop => _isDarkMode ? const Color(0xFF0D0B24) : const Color(0xFFF0F4FF);
  Color get _bgGradientBottom => _isDarkMode ? const Color(0xFF1A1040) : const Color(0xFFDDE6F5);
  Color get _surfaceColor => _isDarkMode ? const Color(0xFF1E293B) : Colors.white;
  Color get _headerSurface => _isDarkMode ? const Color(0xFF1E293B) : Colors.white;
  Color get _textColor => _isDarkMode ? Colors.white : const Color(0xFF0F172A);
  Color get _subtitleColor => _isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get _accentCyan => const Color(0xFF00B8D9);
  Color get _accentGold => const Color(0xFFFFD700);
  Color get _borderColor => _isDarkMode
      ? Colors.white.withValues(alpha: 0.08)
      : const Color(0xFF94A3B8).withValues(alpha: 0.25);
  Color get _cardBorder => _isDarkMode
      ? _accentCyan.withValues(alpha: 0.3)
      : _accentCyan.withValues(alpha: 0.45);
  Color get _dividerColor => _isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : const Color(0xFF94A3B8).withValues(alpha: 0.2);

  @override
  void initState() {
    super.initState();
    TeacherAnalyticsService.initializeMockData();
    _loadData();
    _loadCreatedStudents();
    // Real-time refresh every 2 seconds
    _liveTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _analyticsService.tickLiveData();
      _loadData();
    });
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }

  void _loadData() {
    setState(() {
      _classAnalytics = _analyticsService.getClassAnalytics('class1');
      _alerts = _analyticsService.getUnresolvedAlerts();
    });
  }

  Future<void> _loadCreatedStudents() async {
    try {
      final students = await _authService.fetchStudents();
      // Feed the real backend students into the analytics "Student Progress"
      // view. New students start at zero XP / accuracy (no hardcoded data).
      final performances = students.map((row) {
        final lrn = (row['lrn'] as String?)?.trim();
        final email = (row['email'] as String?)?.trim();
        return StudentPerformance(
          studentId: row['id'] as String,
          lrn: (lrn != null && lrn.isNotEmpty)
              ? lrn
              : (email ?? (row['id'] as String)),
          studentName: row['full_name'] as String? ?? 'Student',
          totalXP: (row['total_xp'] as int?) ?? 0,
          level: (((row['total_xp'] as int?) ?? 0) ~/ 500) + 1,
          accuracy: 0.0,
          gamesPlayed: 0,
          gamesWon: 0,
          currentQuarter: Quarter.quarter1,
          isActive: false,
          quarterProgress: const [],
          strugglingWords: const [],
          lastActive: DateTime.now(),
        );
      }).toList();

      if (!mounted) return;
      _analyticsService.setStudentsFromBackend(performances);
      setState(() {
        _createdStudents = students;
        _loadData();
      });
    } catch (_) {
      // Backend unreachable; keep whatever is already shown.
    }
  }

  Future<void> _showAddStudentDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => const AddStudentDialog(),
    );
    if (created == true && mounted) {
      await _loadCreatedStudents();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student account created successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget _buildCreatedStudentsPanel() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.groups_outlined, color: _accentCyan, size: 20),
              const SizedBox(width: 8),
              Text(
                'STUDENT ACCOUNTS (${_createdStudents.length})',
                style: TextStyle(
                  color: _textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _showAddStudentDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB5179E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('ADD STUDENT'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_createdStudents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No students yet. Tap ADD STUDENT to create an LRN/Gmail account.',
                style: TextStyle(color: _subtitleColor, fontSize: 12),
              ),
            )
          else
            ..._createdStudents.map((student) {
              final lrn = student['lrn'] as String?;
              final email = student['email'] as String?;
              final identifiers = [
                if (lrn != null && lrn.isNotEmpty) 'LRN: $lrn',
                if (email != null && email.isNotEmpty) 'Gmail: $email',
              ].join('  •  ');
              return ListTile(
                dense: true,
                leading: CircleAvatar(
                  backgroundColor: _accentCyan.withValues(alpha: 0.2),
                  child: Icon(Icons.person, color: _accentCyan, size: 18),
                ),
                title: Text(
                  student['full_name'] as String? ?? 'Student',
                  style: TextStyle(color: _textColor, fontSize: 13),
                ),
                subtitle: Text(
                  identifiers,
                  style: TextStyle(color: _subtitleColor, fontSize: 11),
                ),
              );
            }),
        ],
      ),
    );
  }

  void _showStudentDetails(BuildContext context, StudentPerformance student) {
    setState(() {
      _selectedStudent = student;
    });
  }

  void _showAlertDetails(BuildContext context, PerformanceAlert alert) {
    final student = _analyticsService.getStudentPerformance(alert.studentId);
    if (student == null) return;
    _showStudentDetails(context, student);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGradientTop,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_bgGradientTop, _bgGradientBottom],
          ),
        ),
        child: SafeArea(
          child: DashboardTheme(
            isDark: _isDarkMode,
            child: Column(
              children: [
                // 1. TOP HEADER BAR
                _buildTopHeaderBar(),
                
                // 2. MAIN BODY CONTENT
                Expanded(
                  child: _selectedStudent != null
                      ? StudentDetailsContent(
                          student: _selectedStudent!,
                          onBack: () => setState(() => _selectedStudent = null),
                        )
                      : _buildTabContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TOP NAVIGATION HEADER
  Widget _buildTopHeaderBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: _headerSurface.withValues(alpha: _isDarkMode ? 0.85 : 0.95),
        border: Border(
          bottom: BorderSide(
            color: _borderColor,
            width: 1,
          ),
        ),
        boxShadow: _isDarkMode
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          // Logo & Diamond Symbols
          Row(
            children: [
              Image.asset(
                'smartspark_logo.png',
                height: 36,
                errorBuilder: (context, error, stackTrace) => Row(
                  children: [
                    _buildColoredDiamond(const Color(0xFFFF4757)),
                    const SizedBox(width: 3),
                    _buildColoredDiamond(const Color(0xFFFFB703)),
                    const SizedBox(width: 3),
                    _buildColoredDiamond(const Color(0xFF00E5FF)),
                    const SizedBox(width: 3),
                    _buildColoredDiamond(const Color(0xFF10B981)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'SmartSpark',
                style: TextStyle(
                  color: _accentGold,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(width: 32),

          // Center Navigation Tabs
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildNavTab(0, 'Dashboard'),
                  const SizedBox(width: 16),
                  _buildNavTab(1, 'Prepare'),
                  const SizedBox(width: 16),
                  _buildNavTab(2, 'Teach'),
                  const SizedBox(width: 16),
                  _buildNavTab(3, 'Assess'),
                  const SizedBox(width: 16),
                  _buildNavTab(4, 'Monitor'),
                ],
              ),
            ),
          ),

          // Right Top Icons & Profile
          Row(
            children: [
              // Heart / Energy counter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4757).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFF4757).withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.favorite, color: Color(0xFFFF4757), size: 16),
                    SizedBox(width: 4),
                    Text(
                      '100',
                      style: TextStyle(color: Color(0xFFFF4757), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Light / Dark Mode Toggle
              Tooltip(
                message: _isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                child: InkWell(
                  onTap: () => setState(() => _isDarkMode = !_isDarkMode),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isDarkMode
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFF1E293B).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isDarkMode
                            ? Colors.white.withValues(alpha: 0.15)
                            : const Color(0xFF64748B).withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: _isDarkMode ? const Color(0xFFFFD700) : const Color(0xFF334155),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isDarkMode ? 'Light' : 'Dark',
                          style: TextStyle(
                            color: _isDarkMode ? Colors.white70 : const Color(0xFF334155),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Alerts Bell with Badge
              Stack(
                children: [
                  IconButton(
                    key: const ValueKey('alerts_bell'),
                    icon: Icon(Icons.notifications_none_rounded, color: _textColor),
                    onPressed: () {
                      if (_alerts.isNotEmpty) {
                        _showAlertDetails(context, _alerts.first);
                      }
                    },
                  ),
                  if (_alerts.isNotEmpty)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF4757),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '${_alerts.length}',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Teacher Profile Avatar & Logout Dropdown
              PopupMenuButton<String>(
                color: _surfaceColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onSelected: (value) async {
                  if (value == 'logout') {
                    await _authService.logout();
                    if (!mounted) return;
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person, color: _textColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _authService.currentUser?.name ?? 'Teacher',
                          style: TextStyle(color: _textColor),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Color(0xFFFF4757), size: 20),
                        SizedBox(width: 8),
                        Text('Logout', style: TextStyle(color: Color(0xFFFF4757))),
                      ],
                    ),
                  ),
                ],
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _accentCyan, width: 2),
                      ),
                      child: const CircleAvatar(
                        radius: 16,
                        backgroundImage: AssetImage('smartspark_logo.png'),
                        backgroundColor: Color(0xFF6366F1),
                        child: Icon(Icons.person, size: 18, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down, color: _subtitleColor, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColoredDiamond(Color color) {
    return Transform.rotate(
      angle: 0.785398, // 45 deg
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildNavTab(int index, String label) {
    final isSelected = _selectedTab == index && _selectedStudent == null;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = index;
          _selectedStudent = null;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _accentCyan.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? Border.all(color: _accentCyan.withValues(alpha: 0.5)) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? _accentCyan : _subtitleColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 1:
        return Column(
          children: [
            _buildCreatedStudentsPanel(),
            Expanded(
              child: StudentProgressContent(
                onStudentTap: (student) => _showStudentDetails(context, student),
              ),
            ),
          ],
        );
      case 2:
        return const WordAnalyticsContent();
      case 3:
        return const ExportReportContent();
      case 4:
        return _buildAlertsSection();
      case 0:
      default:
        return _buildDashboardMainLayout();
    }
  }

  // MAIN DASHBOARD LAYOUT MATCHING USER'S SCREENSHOT
  Widget _buildDashboardMainLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-header Row: Dashboard Title + Class Selector & Alerts Chip
          _buildSubHeaderRow(),
          const SizedBox(height: 24),

          // Top Cards Grid: Combined Overall Score & Work Assigned + 3 Performance Category Cards
          _buildTopMetricCardsSection(),
          const SizedBox(height: 28),

          // Bottom Table: Students Proficiency
          _buildStudentsProficiencySection(),
        ],
      ),
    );
  }

  // SUB-HEADER ROW
  Widget _buildSubHeaderRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: _textColor,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 24),

            // Class Dropdown Selector Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _surfaceColor.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: Colors.amber, size: 18),
                  const SizedBox(width: 6),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedClass,
                      dropdownColor: _surfaceColor,
                      icon: Icon(Icons.keyboard_arrow_down, color: _subtitleColor, size: 18),
                      style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 14),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedClass = val);
                      },
                      items: ['Class A', 'Class B', 'Class C'].map((c) {
                        return DropdownMenuItem(value: c, child: Text(c));
                      }).toList(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Avatar stack (+8)
                  Row(
                    children: [
                      _buildMiniAvatar(Colors.pinkAccent, 'S'),
                      Transform.translate(offset: const Offset(-6, 0), child: _buildMiniAvatar(Colors.lightBlueAccent, 'D')),
                      Transform.translate(offset: const Offset(-12, 0), child: _buildMiniAvatar(Colors.orangeAccent, 'A')),
                      Transform.translate(offset: const Offset(-18, 0), child: _buildMiniAvatar(Colors.purpleAccent, 'R')),
                      Text('+8', style: TextStyle(color: _subtitleColor, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        // Alerts Badge Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFF4757).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFF4757).withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt, color: Color(0xFFFF4757), size: 18),
              const SizedBox(width: 6),
              Text(
                'Alerts ${_alerts.length}',
                style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(width: 6),
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF4757),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${_alerts.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniAvatar(Color color, String letter) {
    return CircleAvatar(
      radius: 11,
      backgroundColor: color,
      child: Text(
        letter,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  // TOP METRIC CARDS SECTION
  Widget _buildTopMetricCardsSection() {
    final overallAccuracy = ((_classAnalytics?.classAverageAccuracy ?? 0.68) * 100).toStringAsFixed(0);
    final totalStudents = _classAnalytics?.students.length ?? 20;
    final masteredCount = _classAnalytics?.students.where((s) => s.accuracy >= 0.8).length ?? 5;
    final workingCount = _classAnalytics?.students.where((s) => s.accuracy >= 0.6 && s.accuracy < 0.8).length ?? 10;
    final attentionCount = _classAnalytics?.students.where((s) => s.accuracy < 0.6).length ?? 5;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // LEFT CARD: Overall Class Score & Work Assigned (Combined container)
          Expanded(
            flex: 12,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _cardBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: _isDarkMode
                        ? _accentCyan.withValues(alpha: 0.12)
                        : Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                children: [
                  // 1. Overall Class Score
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Overall Class Score',
                          style: TextStyle(color: _textColor, fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              '$overallAccuracy%',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: _textColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Custom Trophy 🏆 Artwork Widget
                            _buildTrophyGraphic(),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Grade average 71%',
                          style: TextStyle(color: _subtitleColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 100,
                    color: _dividerColor,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                  ),

                  // 2. Work Assigned
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Work Assigned',
                          style: TextStyle(color: _textColor, fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              '36',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: _textColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Custom Bubble Donut Chart Graphic
                            _buildBubbleDonutGraphic(),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Grade average 38%',
                          style: TextStyle(color: _subtitleColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),

          // RIGHT CARDS: 3 Performance Category Cards
          Expanded(
            flex: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card 1: Mastered / Green
                Expanded(
                  child: _buildCategoryMetricCard(
                    count: masteredCount,
                    percentageText: '${((masteredCount / totalStudents) * 100).toStringAsFixed(0)}% of class',
                    gradeAvgText: 'grade avg 82%',
                    bgColor: const Color(0xFF70E000), // Lime Green
                    avatarLetter: 'S',
                  ),
                ),
                const SizedBox(width: 12),

                // Card 2: Working Towards / Gold Yellow
                Expanded(
                  child: _buildCategoryMetricCard(
                    count: workingCount,
                    percentageText: '${((workingCount / totalStudents) * 100).toStringAsFixed(0)}% of class',
                    gradeAvgText: 'grade avg 50%',
                    bgColor: const Color(0xFFFFB703), // Gold Yellow
                    avatarLetter: 'D',
                  ),
                ),
                const SizedBox(width: 12),

                // Card 3: Needing Attention / Coral Red
                Expanded(
                  child: _buildCategoryMetricCard(
                    count: attentionCount,
                    percentageText: '${((attentionCount / totalStudents) * 100).toStringAsFixed(0)}% of class',
                    gradeAvgText: 'grade avg 15%',
                    bgColor: const Color(0xFFFF4757), // Coral Red
                    avatarLetter: 'C',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Trophy Artwork
  Widget _buildTrophyGraphic() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF70E000).withValues(alpha: 0.15),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.emoji_events_rounded, color: const Color(0xFF70E000), size: 48),
          Positioned(
            top: 6,
            right: 12,
            child: Icon(Icons.star, color: _accentGold, size: 14),
          ),
        ],
      ),
    );
  }

  // Bubble Matrix / Donut Artwork
  Widget _buildBubbleDonutGraphic() {
    return SizedBox(
      width: 70,
      height: 70,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer bubble dots ring
          ...List.generate(8, (i) {
            final double angle = (i * 45) * (3.14159 / 180);
            final double radius = 26.0;
            final double x = radius * double.parse(cos(angle).toStringAsFixed(4));
            final double y = radius * double.parse(sin(angle).toStringAsFixed(4));
            final Color dotColor = i % 2 == 0 ? const Color(0xFF70E000) : const Color(0xFFFFB703);
            return Positioned(
              left: 35 + x - 5,
              top: 35 + y - 5,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
          // Center core dot
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Color(0xFF70E000),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  // Category Metric Card
  Widget _buildCategoryMetricCard({
    required int count,
    required String percentageText,
    required String gradeAvgText,
    required Color bgColor,
    required String avatarLetter,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: bgColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Row: Count & Avatar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
              CircleAvatar(
                radius: 14,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                child: Text(
                  avatarLetter,
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Subtexts
          Text(
            percentageText,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            gradeAvgText,
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // STUDENTS PROFICIENCY TABLE SECTION
  Widget _buildStudentsProficiencySection() {
    final students = _classAnalytics?.students ?? [];

    return Container(
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDarkMode ? 0.2 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title & Filters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Students Proficiency',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _textColor,
                ),
              ),
              Row(
                children: [
                  // Learning Objectives Button
                  TextButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.info_outline_rounded, size: 16, color: _subtitleColor),
                    label: Text(
                      'Learning Objectives',
                      style: TextStyle(color: _subtitleColor, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // All Strands Dropdown Button
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isDarkMode
                          ? Colors.white.withValues(alpha: 0.05)
                          : const Color(0xFF64748B).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _dividerColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedStrandFilter,
                        dropdownColor: _surfaceColor,
                        style: TextStyle(color: _textColor, fontSize: 13, fontWeight: FontWeight.w600),
                        icon: Icon(Icons.keyboard_arrow_down, color: _subtitleColor, size: 16),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedStrandFilter = val);
                        },
                        items: ['All Strands', 'Vocabulary', 'Spelling', 'Grammar'].map((s) {
                          return DropdownMenuItem(value: s, child: Text(s));
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Table Headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(flex: 4, child: Text('FULL NAME', style: TextStyle(color: _subtitleColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8))),
                Expanded(flex: 3, child: Center(child: Text('WORK COMPLETED', style: TextStyle(color: _subtitleColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8)))),
                Expanded(flex: 4, child: Center(child: Text('AVERAGE SCORE', style: TextStyle(color: _subtitleColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8)))),
                Expanded(flex: 2, child: Center(child: Text('NEEDING ATTENTION', style: TextStyle(color: _subtitleColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8)))),
                Expanded(flex: 2, child: Center(child: Text('WORKING TOWARDS', style: TextStyle(color: _subtitleColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8)))),
                Expanded(flex: 2, child: Center(child: Text('MASTERED', style: TextStyle(color: _subtitleColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8)))),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Student Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: students.isEmpty ? 3 : students.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (students.isEmpty) {
                // Fallback mock representation matching screenshot names
                final mockData = [
                  {'name': 'Sabine Klein', 'completed': '33 / 36', 'score': 23, 'attention': 45, 'working': 8, 'mastered': 7, 'color': const Color(0xFFFF4757)},
                  {'name': 'Dante Podenzana', 'completed': '31 / 36', 'score': 53, 'attention': 6, 'working': 35, 'mastered': 19, 'color': const Color(0xFFFFB703)},
                  {'name': 'Susan Chan', 'completed': '27 / 36', 'score': 82, 'attention': 1, 'working': 14, 'mastered': 45, 'color': const Color(0xFF70E000)},
                ];
                final item = mockData[index % mockData.length];
                return _buildStudentRowContainer(
                  name: item['name'] as String,
                  completed: item['completed'] as String,
                  scorePct: item['score'] as int,
                  needingAttentionCount: item['attention'] as int,
                  workingTowardsCount: item['working'] as int,
                  masteredCount: item['mastered'] as int,
                  scoreColor: item['color'] as Color,
                  onTap: () {},
                );
              }

              final student = students[index];
              final scorePct = (student.accuracy * 100).toInt();
              final Color scoreColor = scorePct >= 80
                  ? const Color(0xFF70E000)
                  : scorePct >= 50
                      ? const Color(0xFFFFB703)
                      : const Color(0xFFFF4757);

              // Calculate mock counts for student metrics
              final needingAttentionCount = student.strugglingWords.length * 3 + (scorePct < 60 ? 5 : 1);
              final workingTowardsCount = (student.gamesPlayed * 2) % 30 + 5;
              final masteredCount = (student.gamesWon * 3) % 40 + 7;

              return _buildStudentRowContainer(
                name: student.studentName,
                completed: '${(student.currentQuarterCompletion * 36).toInt()} / 36',
                scorePct: scorePct,
                needingAttentionCount: needingAttentionCount,
                workingTowardsCount: workingTowardsCount,
                masteredCount: masteredCount,
                scoreColor: scoreColor,
                onTap: () => _showStudentDetails(context, student),
              );
            },
          ),
        ],
      ),
    );
  }

  // Student Row Card Container
  Widget _buildStudentRowContainer({
    required String name,
    required String completed,
    required int scorePct,
    required int needingAttentionCount,
    required int workingTowardsCount,
    required int masteredCount,
    required Color scoreColor,
    required VoidCallback onTap,
  }) {
    // Soft row background tint matching screenshot pastel/dark row containers
    final Color rowBg = scoreColor.withValues(alpha: 0.1);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: rowBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scoreColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            // Full Name & Avatar
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: scoreColor.withValues(alpha: 0.3),
                    child: Text(
                      name.isNotEmpty ? name[0] : 'S',
                      style: TextStyle(color: scoreColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Work Completed
            Expanded(
              flex: 3,
              child: Center(
                child: Text(
                  completed,
                  style: TextStyle(color: _textColor, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),

            // Average Score Progress Bar
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: _isDarkMode
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFF64748B).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      FractionallySizedBox(
                        widthFactor: scorePct / 100.0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: scoreColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          '$scorePct%',
                          style: TextStyle(
                            color: scorePct > 40 ? Colors.black87 : Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Needing Attention Circle Badge
            Expanded(
              flex: 2,
              child: Center(
                child: _buildCircleBadge(needingAttentionCount, const Color(0xFFFF4757)),
              ),
            ),

            // Working Towards Circle Badge
            Expanded(
              flex: 2,
              child: Center(
                child: _buildCircleBadge(workingTowardsCount, const Color(0xFFFFB703)),
              ),
            ),

            // Mastered Circle Badge
            Expanded(
              flex: 2,
              child: Center(
                child: _buildCircleBadge(masteredCount, const Color(0xFF70E000)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleBadge(int count, Color color) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w900,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // ALERTS DRAWER / CONTENT VIEW
  Widget _buildAlertsSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF4757), size: 28),
              const SizedBox(width: 12),
              Text(
                'Performance Alerts (${_alerts.length})',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _textColor),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _alerts.isEmpty
                ? Center(child: Text('No active alerts', style: TextStyle(color: _subtitleColor)))
                : ListView.builder(
                    itemCount: _alerts.length,
                    itemBuilder: (context, index) {
                      final alert = _alerts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFF4757).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(alert.studentName, style: TextStyle(fontWeight: FontWeight.bold, color: _textColor, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text(alert.message, style: const TextStyle(color: Color(0xFFFF4757))),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => _showAlertDetails(context, alert),
                              child: const Text('View'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
