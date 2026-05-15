import 'package:flutter/material.dart';
import 'symptom_data.dart';
import 'screen5_confidence.dart';

class TriggerCardsScreen extends StatefulWidget {
  final SymptomData data;
  const TriggerCardsScreen({super.key, required this.data});

  @override
  State<TriggerCardsScreen> createState() => _TriggerCardsScreenState();
}

class _TriggerCardsScreenState extends State<TriggerCardsScreen>
    with TickerProviderStateMixin {
  static const Color _bg = Color(0xFF0D1F1A);
  static const Color _primary = Color(0xFF1D9E75);

  final List<_TriggerCard> _cards = [
    _TriggerCard('🍔', 'Ate something unusual recently?', 'Diet'),
    _TriggerCard('😓', 'Been under stress or anxiety?', 'Mental'),
    _TriggerCard('😴', 'Missed sleep or rest?', 'Sleep'),
    _TriggerCard('🌿', 'Recent outdoor exposure?', 'Environment'),
  ];

  int _currentIndex = 0;
  final Map<String, bool> _answers = {};
  Offset _dragOffset = Offset.zero;
  double _dragAngle = 0;
  late AnimationController _swipeController;
  late Animation<Offset> _swipeAnim;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void dispose() {
    _swipeController.dispose();
    super.dispose();
  }

  bool get _allAnswered => _currentIndex >= _cards.length;

  void _swipe(bool yes) {
    if (_isAnimating || _allAnswered) return;
    final card = _cards[_currentIndex];
    _answers[card.question] = yes;
    _animateSwipe(yes);
  }

  void _animateSwipe(bool right) {
    _isAnimating = true;
    final endX = right ? 500.0 : -500.0;
    _swipeAnim = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endX, 0),
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));
    _swipeController.forward(from: 0).whenComplete(() {
      setState(() {
        _currentIndex++;
        _dragOffset = Offset.zero;
        _dragAngle = 0;
        _isAnimating = false;
      });
      _swipeController.reset();
    });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_isAnimating) return;
    setState(() {
      _dragOffset += d.delta;
      _dragAngle = _dragOffset.dx * 0.0015;
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_isAnimating) return;
    if (_dragOffset.dx.abs() > 100) {
      _swipe(_dragOffset.dx > 0);
    } else {
      setState(() {
        _dragOffset = Offset.zero;
        _dragAngle = 0;
      });
    }
  }

  void _next() {
    final updated = widget.data.copyWith(triggers: _answers);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ConfidenceScreen(data: updated)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              child: Text(
                'Tell us more about your situation',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 15,
                ),
              ),
            ),
            Expanded(child: _buildCardStack()),
            _buildSwipeHints(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF142420),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _primary.withOpacity(0.2)),
              ),
              child: Icon(Icons.chevron_left, color: _primary, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: List.generate(
                5,
                (i) => Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i <= 3 ? _primary : _primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.favorite_border,
            color: _primary.withOpacity(0.5),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildCardStack() {
    if (_allAnswered) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'All questions answered',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Background cards (stacked with slight rotation)
        for (int i = _cards.length - 1; i > _currentIndex; i--)
          _buildStaticCard(_cards[i], i - _currentIndex),
        // Top draggable card
        if (_currentIndex < _cards.length)
          _buildDraggableCard(_cards[_currentIndex]),
      ],
    );
  }

  Widget _buildStaticCard(_TriggerCard card, int depth) {
    final scale = 1.0 - (depth * 0.04);
    final yOffset = depth * 12.0;
    return Transform.translate(
      offset: Offset(0, yOffset),
      child: Transform.scale(scale: scale, child: _cardWidget(card, 0, 0)),
    );
  }

  Widget _buildDraggableCard(_TriggerCard card) {
    Widget child = AnimatedBuilder(
      animation:
          _isAnimating ? _swipeController : const AlwaysStoppedAnimation(0),
      builder: (context, _) {
        final offset = _isAnimating ? _swipeAnim.value : _dragOffset;
        final angle = _isAnimating ? offset.dx * 0.0015 : _dragAngle;
        return Transform.translate(
          offset: offset,
          child: Transform.rotate(
            angle: angle,
            child: _cardWidget(card, offset.dx, angle),
          ),
        );
      },
    );

    if (_isAnimating) return child;

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: child,
    );
  }

  Widget _cardWidget(_TriggerCard card, double dx, double angle) {
    return Container(
      width: 320,
      height: 190,
      decoration: BoxDecoration(
        color: const Color(0xFF142420),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primary.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(24),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 12),
              Text(
                card.question,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  card.category,
                  style: TextStyle(
                    color: _primary.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          // YES stamp
          if (dx > 30)
            Positioned(
              top: 12,
              left: 12,
              child: Transform.rotate(
                angle: -0.3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: _primary, width: 2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'YES',
                    style: TextStyle(
                      color: _primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          // NO stamp
          if (dx < -30)
            Positioned(
              top: 12,
              right: 12,
              child: Transform.rotate(
                angle: 0.3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE24B4A),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'NO',
                    style: TextStyle(
                      color: Color(0xFFE24B4A),
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSwipeHints() {
    if (_allAnswered) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.arrow_back,
          color: const Color(0xFFE24B4A).withOpacity(0.6),
          size: 18,
        ),
        const SizedBox(width: 4),
        Text(
          'No',
          style: TextStyle(
            color: const Color(0xFFE24B4A).withOpacity(0.6),
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 32),
        Text(
          '${_cards.length - _currentIndex} card${_cards.length - _currentIndex == 1 ? '' : 's'} left',
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
        ),
        const SizedBox(width: 32),
        Text(
          'Yes',
          style: TextStyle(color: _primary.withOpacity(0.6), fontSize: 13),
        ),
        const SizedBox(width: 4),
        Icon(Icons.arrow_forward, color: _primary.withOpacity(0.6), size: 18),
      ],
    );
  }
}

class _TriggerCard {
  final String emoji;
  final String question;
  final String category;
  const _TriggerCard(this.emoji, this.question, this.category);
}
