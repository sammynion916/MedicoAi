import 'package:flutter/material.dart';
import 'symptom_data.dart';
import 'screen4_trigger_cards.dart';

class TimelineScreen extends StatefulWidget {
  final SymptomData data;
  const TimelineScreen({super.key, required this.data});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  int _step = 1; // 0=Today, 1=2Days, 2=1Week, 3=2Weeks, 4=1Month+

  static const Color _bg = Color(0xFF0D1F1A);
  static const Color _primary = Color(0xFF1D9E75);

  static const List<String> _labels = [
    'Today',
    '2 Days',
    '1 Week',
    '2 Weeks',
    '1 Month+',
  ];

  // As duration increases, background shifts warmer (urgency cue)
  Color get _tintColor {
    switch (_step) {
      case 0:
        return const Color(0xFF0D1F1A); // pure dark teal
      case 1:
        return const Color(0xFF0F1E18);
      case 2:
        return const Color(0xFF1A1A0F);
      case 3:
        return const Color(0xFF1F1608);
      case 4:
        return const Color(0xFF1F1005);
      default:
        return const Color(0xFF0D1F1A);
    }
  }

  void _next() {
    final updated = widget.data.copyWith(duration: _labels[_step]);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TriggerCardsScreen(data: updated)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      color: _tintColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              const Spacer(),
              Text(
                'When did this start?',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder:
                    (child, anim) =>
                        FadeTransition(opacity: anim, child: child),
                child: Text(
                  _labels[_step],
                  key: ValueKey(_step),
                  style: TextStyle(
                    color: _primary,
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _buildSlider(),
              const Spacer(),
              _buildNextButton(),
              const SizedBox(height: 16),
            ],
          ),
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
              children: List.generate(5, (i) {
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i <= 2 ? _primary : _primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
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

  Widget _buildSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primary,
              inactiveTrackColor: _primary.withOpacity(0.15),
              thumbColor: _primary,
              overlayColor: _primary.withOpacity(0.15),
              thumbShape: _PlusThumb(),
              trackHeight: 4,
              tickMarkShape: SliderTickMarkShape.noTickMark,
            ),
            child: Slider(
              value: _step.toDouble(),
              min: 0,
              max: 4,
              divisions: 4,
              onChanged: (v) => setState(() => _step = v.round()),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:
                _labels.asMap().entries.map((e) {
                  return Text(
                    e.value,
                    style: TextStyle(
                      color:
                          e.key == _step
                              ? _primary
                              : Colors.white.withOpacity(0.3),
                      fontSize: 11,
                      fontWeight:
                          e.key == _step ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    return Padding(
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
            'Next',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

// ── Plus-shaped thumb ─────────────────────────────────────────────────────────
class _PlusThumb extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    const r = 14.0;
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFF0D1F1A));
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = const Color(0xFF1D9E75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Plus icon
    final p =
        Paint()
          ..color = const Color(0xFF1D9E75)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - 6, center.dy),
      Offset(center.dx + 6, center.dy),
      p,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - 6),
      Offset(center.dx, center.dy + 6),
      p,
    );
  }
}
