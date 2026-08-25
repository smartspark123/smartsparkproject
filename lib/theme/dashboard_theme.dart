import 'package:flutter/material.dart';

/// InheritedWidget that propagates the dashboard light/dark mode
/// to all sub-screens (Prepare, Teach, Assess, Monitor tabs).
class DashboardTheme extends InheritedWidget {
  final bool isDark;

  const DashboardTheme({
    super.key,
    required this.isDark,
    required super.child,
  });

  static DashboardTheme of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<DashboardTheme>();
    // Fallback to dark if used outside the tree (shouldn't happen).
    return result ?? const DashboardTheme(isDark: true, child: SizedBox.shrink());
  }

  // ── Color tokens ──────────────────────────────────────────────────────────

  Color get surface => isDark ? const Color(0xFF1E293B) : Colors.white;

  Color get text => isDark ? Colors.white : const Color(0xFF0F172A);

  Color get subtitle => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  Color get accent => const Color(0xFF6366F1);

  Color get accentCyan => const Color(0xFF00B8D9);

  Color get divider => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : const Color(0xFF94A3B8).withValues(alpha: 0.2);

  Color get codeBackground => isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

  Color get codeBorder =>
      isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

  Color get codeText =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);

  Color get iconBackground => isDark
      ? const Color(0xFF0F172A).withValues(alpha: 0.4)
      : const Color(0xFF64748B).withValues(alpha: 0.1);

  Color get sessionBackground => isDark
      ? const Color(0xFF0F172A).withValues(alpha: 0.4)
      : const Color(0xFF64748B).withValues(alpha: 0.07);

  Color get infoBackground => isDark
      ? const Color(0xFF0F172A).withValues(alpha: 0.4)
      : const Color(0xFF64748B).withValues(alpha: 0.07);

  Color get shadow =>
      Colors.black.withValues(alpha: isDark ? 0.15 : 0.06);

  Color get progressTrack =>
      isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);

  @override
  bool updateShouldNotify(DashboardTheme oldWidget) => isDark != oldWidget.isDark;
}
