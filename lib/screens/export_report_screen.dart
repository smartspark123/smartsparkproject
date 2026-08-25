import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/teacher_analytics_service.dart';
import '../theme/dashboard_theme.dart';

class ExportReportContent extends StatefulWidget {
  const ExportReportContent({super.key});

  @override
  State<ExportReportContent> createState() => _ExportReportContentState();
}

class _ExportReportContentState extends State<ExportReportContent> {
  final TeacherAnalyticsService _analyticsService = TeacherAnalyticsService();
  late String _csv;

  @override
  void initState() {
    super.initState();
    _csv = _analyticsService.exportClassReportCsv();
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _csv));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text('CSV copied to clipboard'),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  int get _rowCount => _csv.split('\n').where((l) => l.trim().isNotEmpty).length - 1;

  @override
  Widget build(BuildContext context) {
    final t = DashboardTheme.of(context);

    return Container(
      padding: const EdgeInsets.only(right: 24.0, bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Export Report',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                  letterSpacing: -0.5,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _copyToClipboard,
                icon: const Icon(Icons.copy_rounded, size: 20),
                label: const Text('Copy CSV'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Info banner with stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.divider),
              boxShadow: [
                BoxShadow(color: t.shadow, blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: t.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.table_chart_rounded, color: t.accent, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Class Report Ready',
                        style: TextStyle(
                          color: t.text,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_rowCount student records • Paste into Excel or Google Sheets',
                        style: TextStyle(color: t.subtitle, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.description_rounded, size: 20, color: t.subtitle.withValues(alpha: 0.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: t.codeBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.codeBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(color: t.shadow, blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Code-editor style title bar (playful)
                  Row(
                    children: [
                      _dot(const Color(0xFFFF4757)),
                      const SizedBox(width: 6),
                      _dot(const Color(0xFFF59E0B)),
                      const SizedBox(width: 6),
                      _dot(const Color(0xFF10B981)),
                      const SizedBox(width: 12),
                      Text(
                        'report.csv',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: t.subtitle,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.lock_rounded, size: 14, color: t.subtitle.withValues(alpha: 0.4)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(color: t.codeBorder, height: 1),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      child: SelectableText(
                        _csv,
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'monospace',
                          color: t.codeText,
                          height: 1.6,
                        ),
                      ),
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

  Widget _dot(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
