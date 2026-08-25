import 'package:flutter/material.dart' hide Badge;
import 'dart:async';
import 'dart:math';
import '../../models/vocabulary.dart';
import '../../models/gamification.dart';
import '../../services/gamification_service.dart';
import '../../services/daily_goal_service.dart';

class MemoryMatchScreen extends StatefulWidget {
  final Quarter quarter;
  final String studentId;

  const MemoryMatchScreen({
    super.key,
    required this.quarter,
    required this.studentId,
  });

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  late List<VocabularyWord> _words;
  late List<MemoryCard> _cards;
  List<MemoryCard> _flippedCards = [];
  bool _isProcessing = false;
  int _matchesFound = 0;
  int _moves = 0;
  int _score = 0;
  int _streak = 0;
  int _correctAnswers = 0;
  int _totalAttempts = 0;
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
    _cards = _generateCards();
    _cards.shuffle(Random());
  }

  List<MemoryCard> _generateCards() {
    final List<MemoryCard> cards = [];
    final selectedWords = _words.take(4).toList(); // 4 pairs (8 cards total for clean 3x3 layout with 8 cards)

    for (final word in selectedWords) {
      cards.add(MemoryCard(
        id: '${word.word}_word',
        content: word.word,
        type: CardType.word,
        word: word,
        iconData: Icons.eco,
      ));

      cards.add(MemoryCard(
        id: '${word.word}_definition',
        content: word.definition,
        type: CardType.definition,
        word: word,
        iconData: Icons.wb_sunny,
      ));
    }

    // Include an 9th card if needed for a 3x3 grid or 9-card setup
    if (cards.length == 8) {
      final extraWord = _words.length > 4 ? _words[4] : _words.first;
      cards.add(MemoryCard(
        id: '${extraWord.word}_extra',
        content: extraWord.word,
        type: CardType.word,
        word: extraWord,
        iconData: Icons.park,
      ));
    }

    return cards;
  }

  void _onCardTap(MemoryCard card) {
    if (_isProcessing || card.isFlipped || card.isMatched || _flippedCards.length >= 2) {
      return;
    }

    setState(() {
      card.isFlipped = true;
      _flippedCards.add(card);
    });

    if (_flippedCards.length == 2) {
      _isProcessing = true;
      _moves++;
      _totalAttempts++;
      _checkMatch();
    }
  }

  void _checkMatch() {
    final card1 = _flippedCards[0];
    final card2 = _flippedCards[1];

    if (card1.word.word == card2.word.word) {
      setState(() {
        card1.isMatched = true;
        card2.isMatched = true;
        _matchesFound++;
        _correctAnswers++;
        _score += 150 + (_streak * 50);
        _streak++;
        _flippedCards.clear();
        _isProcessing = false;
      });

      _gamificationService.addXP(widget.studentId, 20 + (_streak * 5));
      _gamificationService.checkStreakBadge(widget.studentId, _streak);

      if (_matchesFound >= 4) {
        _timer?.cancel();
        _onGameComplete();
      }
    } else {
      _streak = 0;
      Future.delayed(const Duration(milliseconds: 900), () {
        setState(() {
          card1.isFlipped = false;
          card2.isFlipped = false;
          _flippedCards.clear();
          _isProcessing = false;
        });
      });
    }
  }

  void _shuffleCards() {
    setState(() {
      _cards.shuffle(Random());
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
      _totalAttempts,
    );
    DailyGoalService().addXp(xpEarned);

    _gamificationService.checkCompletionBadge(widget.studentId, widget.quarter);
    _gamificationService.checkCertificate(
      widget.studentId,
      GameType.memoryMatch,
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
              '🎉 LEVEL COMPLETE!',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            Text('Time: $_formattedTime', style: const TextStyle(color: Colors.white, fontSize: 16)),
            Text('Moves: $_moves', style: const TextStyle(color: Colors.white, fontSize: 16)),
            Text('Score: $_score', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 18, fontWeight: FontWeight.bold)),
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
              // Top App Bar Header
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
                              label: 'MOVES',
                              value: _moves.toString().padLeft(2, '0'),
                              icon: Icons.swap_horiz,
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

                      // Speech Bubble Banner
                      _buildSpeechBubble(),
                      const SizedBox(height: 20),

                      // 3x3 Card Grid Layout
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.99,
                        ),
                        itemCount: _cards.length,
                        itemBuilder: (context, index) {
                          final card = _cards[index];
                          return FlipCardItem(
                            key: ValueKey(card.id),
                            card: card,
                            onTap: () => _onCardTap(card),
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // SHUFFLE CARDS Button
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
                          onPressed: _shuffleCards,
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
                                'SHUFFLE CARDS',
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

  // Top Stat Cards (TIME, MOVES, SCORE)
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

  // Speech Bubble Banner
  Widget _buildSpeechBubble() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF181B3A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38406E)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF7209B7).withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.auto_awesome, color: Color(0xFFFFC300)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '"You\'re doing great! Keep going!"',
              style: TextStyle(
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

class FlipCardItem extends StatefulWidget {
  final MemoryCard card;
  final VoidCallback onTap;

  const FlipCardItem({
    super.key,
    required this.card,
    required this.onTap,
  });

  @override
  State<FlipCardItem> createState() => _FlipCardItemState();
}

class _FlipCardItemState extends State<FlipCardItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.card.isFlipped || widget.card.isMatched) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant FlipCardItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool shouldBeFlipped = widget.card.isFlipped || widget.card.isMatched;
    if (shouldBeFlipped && _controller.status != AnimationStatus.completed) {
      _controller.forward();
    } else if (!shouldBeFlipped && _controller.status != AnimationStatus.dismissed) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final double angle = _animation.value * pi;
          final bool isFrontVisible = angle >= pi / 2;

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle);

          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: isFrontVisible
                ? Transform(
                    transform: Matrix4.identity()..rotateY(pi),
                    alignment: Alignment.center,
                    child: _buildFrontCard(),
                  )
                : _buildBackCard(),
          );
        },
      ),
    );
  }

  Widget _buildBackCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        'assets/cards/card_back.png',
        fit: BoxFit.fill,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildFrontCard() {
    final card = widget.card;
    final bool isWord = card.type == CardType.word;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/cards/card_front.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                card.content.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isWord ? 11.5 : 8.8,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: isWord ? const Color(0xFF0F172A) : const Color(0xFF1E293B),
                  shadows: const [
                    Shadow(
                      color: Colors.white70,
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Icon(
                card.iconData,
                size: 16,
                color: isWord ? const Color(0xFF0284C7) : const Color(0xFFD97706),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MemoryCard {
  final String id;
  final String content;
  final CardType type;
  final VocabularyWord word;
  final IconData iconData;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.content,
    required this.type,
    required this.word,
    required this.iconData,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

enum CardType { word, definition }
