import 'package:flutter/material.dart' hide Badge;
import 'dart:async';
import 'dart:math';
import '../../models/vocabulary.dart';
import '../../models/gamification.dart';
import '../../services/gamification_service.dart';
import '../../services/daily_goal_service.dart';

class WordScrambleScreen extends StatefulWidget {
  final Quarter quarter;
  final String studentId;

  const WordScrambleScreen({
    super.key,
    required this.quarter,
    required this.studentId,
  });

  @override
  State<WordScrambleScreen> createState() => _WordScrambleScreenState();
}

class _WordScrambleScreenState extends State<WordScrambleScreen> {
  late List<VocabularyWord> _words;
  late VocabularyWord _currentWord;
  late List<String> _scrambledLetters;
  late List<String> _userAnswer;
  int _currentWordIndex = 0;
  int _correctAnswers = 0;
  int _score = 0;
  int _streak = 0;
  int _hintsUsed = 0;
  Timer? _timer;
  int _secondsElapsed = 45;
  final GamificationService _gamificationService = GamificationService();

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _startTimer();
    GamificationService.initializeMockData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  String get _formattedTime {
    final minutes = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _initializeGame() {
    _words = VocabularyContent.getWordsForQuarter(widget.quarter);
    _words.shuffle(Random());
    _loadNextWord();
  }

  void _loadNextWord() {
    if (_currentWordIndex < _words.length) {
      setState(() {
        _currentWord = _words[_currentWordIndex];
        _scrambledLetters = _scrambleWord(_currentWord.word);
        _userAnswer = List.filled(_currentWord.word.length, '');
      });
    } else {
      _timer?.cancel();
      _onGameComplete();
    }
  }

  List<String> _scrambleWord(String word) {
    final letters = word.toUpperCase().split('');
    letters.shuffle(Random());
    return letters;
  }

  void _onLetterTap(int index) {
    if (_userAnswer[index].isEmpty) return;

    final letterToReturn = _userAnswer[index];
    setState(() {
      _userAnswer[index] = '';
      // Put letter back to first available empty slot in scrambled
      for (int i = 0; i < _scrambledLetters.length; i++) {
        if (_scrambledLetters[i].isEmpty) {
          _scrambledLetters[i] = letterToReturn;
          break;
        }
      }
    });
  }

  void _onScrambledLetterTap(int letterIndex) {
    final letter = _scrambledLetters[letterIndex];
    if (letter.isEmpty) return;

    final emptyIndex = _userAnswer.indexOf('');
    if (emptyIndex != -1) {
      setState(() {
        _userAnswer[emptyIndex] = letter;
        _scrambledLetters[letterIndex] = '';
      });

      if (!_userAnswer.contains('')) {
        _checkAnswer();
      }
    }
  }

  void _checkAnswer() {
    final answer = _userAnswer.join();
    if (answer.toLowerCase() == _currentWord.word.toLowerCase()) {
      setState(() {
        _correctAnswers++;
        _score += 150 + (_streak * 50);
        _streak++;
      });

      _gamificationService.addXP(widget.studentId, 15 + (_streak * 3));
      _gamificationService.checkStreakBadge(widget.studentId, _streak);

      Future.delayed(const Duration(milliseconds: 400), () {
        setState(() {
          _currentWordIndex++;
          _loadNextWord();
        });
      });
    } else {
      setState(() {
        _streak = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect! Try again.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _shuffleLetters() {
    setState(() {
      final availableLetters = _scrambledLetters.where((l) => l.isNotEmpty).toList();
      availableLetters.shuffle(Random());

      int availableIndex = 0;
      for (int i = 0; i < _scrambledLetters.length; i++) {
        if (_scrambledLetters[i].isNotEmpty) {
          _scrambledLetters[i] = availableLetters[availableIndex++];
        }
      }
    });
  }

  void _onGameComplete() {
    final progress = _gamificationService.getOrCreatePlayerProgress(
      widget.studentId,
      'Student',
    );

    final xpEarned = _gamificationService.recordGameResult(
      widget.studentId,
      true,
      _correctAnswers,
      _words.length,
    );
    DailyGoalService().addXp(xpEarned);

    _gamificationService.checkCompletionBadge(widget.studentId, widget.quarter);
    _gamificationService.checkCertificate(
      widget.studentId,
      GameType.wordScramble,
      widget.quarter,
    );
    _gamificationService.checkLevelAwards(widget.studentId);

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildCompletionDialog(progress),
      );
    }
  }

  Widget _buildCompletionDialog(PlayerProgress progress) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1438),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF00E5FF), width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E5FF).withOpacity(0.3),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎉 GAME COMPLETE!',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            Text('Correct Words: $_correctAnswers/${_words.length}', style: const TextStyle(color: Colors.white, fontSize: 16)),
            Text('Final Score: $_score', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('BACK TO HOME', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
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
            opacity: 1.0, // Full 100% opacity for true original image colors
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header Bar
              _buildTopAppBar(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                  child: Column(
                    children: [
                      // Top Stat Cards (TIME, MOVES, SCORE)
                      Row(
                        children: [
                          Expanded(
                            child: _buildTopStatCard(
                              label: 'TIME',
                              value: _formattedTime,
                              icon: Icons.timer_outlined,
                              iconColor: const Color(0xFF00E5FF),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTopStatCard(
                              label: 'WORD',
                              value: '${_currentWordIndex + 1}/${_words.length}',
                              icon: Icons.extension,
                              iconColor: const Color(0xFFC77DFF),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTopStatCard(
                              label: 'SCORE',
                              value: '$_score',
                              icon: Icons.monetization_on,
                              iconColor: const Color(0xFFFFD700),
                              isGold: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Definition Clue Banner
                      _buildHintBanner(),
                      const SizedBox(height: 28),

                      // User Answer Boxes
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: List.generate(_userAnswer.length, (index) {
                          final letter = _userAnswer[index];
                          return GestureDetector(
                            onTap: () => _onLetterTap(index),
                            child: Container(
                              width: 44,
                              height: 50,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: AssetImage(
                                    letter.isNotEmpty ? 'assets/tiles/tile_selected.png' : 'assets/tiles/tile_slot.png',
                                  ),
                                  fit: BoxFit.fill,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 32),

                      // Scrambled Letter Choices
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: List.generate(_scrambledLetters.length, (index) {
                          final letter = _scrambledLetters[index];
                          return GestureDetector(
                            onTap: () => _onScrambledLetterTap(index),
                            child: Container(
                              width: 48,
                              height: 52,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                image: letter.isNotEmpty
                                    ? const DecorationImage(
                                        image: AssetImage('assets/tiles/tile_default.png'),
                                        fit: BoxFit.fill,
                                      )
                                    : null,
                                border: letter.isNotEmpty ? null : Border.all(color: Colors.white12),
                              ),
                              child: Center(
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    color: Color(0xFFFFD700),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 36),

                      // SHUFFLE LETTERS Button
                      Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFB8500).withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _shuffleLetters,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SHUFFLE LETTERS',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.refresh_rounded, color: Colors.black),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom Nav Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: const BoxDecoration(
          color: Color(0xFF090D20),
          border: Border(top: BorderSide(color: Color(0xFF1E2548), width: 1.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home, 'HOME', false, () => Navigator.pop(context)),
            _buildNavItem(Icons.sports_esports, 'GAMES', true, () {}),
            _buildNavItem(Icons.menu_book, 'QUESTS', false, () {}),
            _buildNavItem(Icons.leaderboard, 'RANKS', false, () {}),
            _buildNavItem(Icons.person, 'ME', false, () {}),
          ],
        ),
      ),
    );
  }

  // Header Bar
  Widget _buildTopAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Scholar Avatar with LV 12
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFB703), Color(0xFF7209B7)],
                  ),
                ),
                child: const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFF151936),
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB703),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'LV 12',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          const Text(
            'WordQuest',
            style: TextStyle(
              color: Color(0xFFFFC300),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),

          // XP Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF151936),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF38406E)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stars, color: Color(0xFFFFD700), size: 14),
                SizedBox(width: 4),
                Text(
                  '2.5K XP',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // Top Stat Card
  Widget _buildTopStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    bool isGold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF13162F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF282F58)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  color: isGold ? const Color(0xFFFFD700) : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Hint / Clue Banner
  Widget _buildHintBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF181B3A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38406E)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF7209B7).withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lightbulb_outline, color: Color(0xFFFFC300)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '"Clue: ${_currentWord.definition}"',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Nav Bar Item
  Widget _buildNavItem(IconData icon, String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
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
            Icon(icon, color: isSelected ? Colors.white : Colors.white54, size: 20),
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
