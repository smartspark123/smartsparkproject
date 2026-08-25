import 'package:flutter/material.dart' hide Badge;
import '../models/gamification.dart';
import '../services/gamification_service.dart';

class CertificateScreen extends StatefulWidget {
  final String studentId;

  const CertificateScreen({super.key, required this.studentId});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  final GamificationService _gamificationService = GamificationService();

  late final PlayerProgress _progress =
      _gamificationService.getOrCreatePlayerProgress(
    widget.studentId,
    'Scholar',
  );

  String get _studentName => _progress.studentName;

  bool _isEarned(Certificate certificate) =>
      _progress.hasCertificate(certificate.id);

  @override
  Widget build(BuildContext context) {
    final earnedCount = _progress.certificates.length;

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
          'MY CERTIFICATES',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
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
        child: earnedCount == 0
            ? _buildEmptyState()
            : ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  _buildSummaryBanner(earnedCount),
                  const SizedBox(height: 18),
                  _buildCategorySection(GameType.memoryMatch),
                  const SizedBox(height: 10),
                  _buildCategorySection(GameType.wordScramble),
                ],
              ),
      ),
    );
  }

  Widget _buildSummaryBanner(int earnedCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF151936),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF00E5FF), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'You have earned $earnedCount of '
              '${CertificateDefinitions.getAllCertificates().length} certificates',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.workspace_premium_outlined,
            color: Colors.white24,
            size: 72,
          ),
          const SizedBox(height: 16),
          const Text(
            'No certificates yet',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Complete a quarter of Memory Match or Word Scramble to earn your first certificate!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'GO PLAY',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Category indicator header + its term cards
  Widget _buildCategorySection(GameType gameType) {
    final certificates = CertificateDefinitions.getCertificatesForGameType(
      gameType,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB5179E), Color(0xFF7209B7)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7209B7).withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                gameType == GameType.memoryMatch
                    ? Icons.extension
                    : Icons.abc,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                certificates.first.categoryName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...certificates.map(
          (certificate) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildTermCard(certificate),
          ),
        ),
      ],
    );
  }

  Widget _buildTermCard(Certificate certificate) {
    final bool earned = _isEarned(certificate);

    return GestureDetector(
      onTap: earned ? () => _showCertificateViewer(certificate) : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: earned
              ? const Color(0xFF151936)
              : const Color(0xFF151936).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: earned ? const Color(0xFFFFD700) : const Color(0xFF28305E),
            width: earned ? 1.5 : 1,
          ),
          boxShadow: earned
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: earned
                    ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: earned
                      ? const Color(0xFFFFD700)
                      : const Color(0xFF28305E),
                ),
              ),
              child: Icon(
                earned ? Icons.workspace_premium : Icons.lock_outline,
                color: earned ? const Color(0xFFFFD700) : Colors.white38,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        certificate.termLabel,
                        style: TextStyle(
                          color: earned
                              ? const Color(0xFFFFD700)
                              : Colors.white38,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      if (earned) ...[
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(
                            _progress.certificates
                                .firstWhere(
                                  (c) => c.id == certificate.id,
                                )
                                .earnedDate,
                          ),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    certificate.description,
                    style: TextStyle(
                      color: earned ? Colors.white : Colors.white38,
                      fontSize: 13,
                      fontWeight: earned ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            if (earned)
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFFFD700),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  // Full certificate PNG viewer with the student name overlaid
  void _showCertificateViewer(Certificate certificate) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFD700), width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                blurRadius: 24,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 2000 / 1414,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double width = constraints.maxWidth;
                  final double height = constraints.maxHeight;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        certificate.imagePath,
                        fit: BoxFit.contain,
                        width: width,
                        height: height,
                      ),
                      // Student name overlay on the certificate name line
                      Positioned(
                        left: width * 0.22,
                        right: width * 0.22,
                        top: height * 0.58,
                        bottom: height * 0.325,
                        child: IgnorePointer(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomCenter,
                            child: Text(
                              _studentName.toUpperCase(),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: TextStyle(
                                color: const Color(0xFF002B66),
                                fontSize: height * 0.048,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 1,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Close button
                      Positioned(
                        top: 8,
                        right: 8,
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
                                  color: Colors.black.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
