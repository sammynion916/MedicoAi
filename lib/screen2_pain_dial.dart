import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'symptom_data.dart';
import 'screen3_timeline.dart';

class PainDialScreen extends StatefulWidget {
  final SymptomData data;
  const PainDialScreen({super.key, required this.data});

  @override
  State<PainDialScreen> createState() => _PainDialScreenState();
}

class _PainDialScreenState extends State<PainDialScreen> {
  int _level = 5;

  static const Color _bg = Color(0xFF0D1F1A);
  static const Color _primary = Color(0xFF1D9E75);

  // Dial arc goes from 210° to 330° (bottom-left to bottom-right, opening downward)
  static const double _startAngle = 210 * math.pi / 180;
  static const double _sweepAngle = 120 * math.pi / 180; // total 120° sweep

  Color get _dialColor {
    if (_level <= 3) return const Color(0xFF378ADD); // blue
    if (_level <= 6) return const Color(0xFFEF9F27); // amber
    return const Color(0xFFE24B4A); // red
  }

  String get _emoji {
    if (_level <= 2) return '😐';
    if (_level <= 4) return '😟';
    if (_level <= 6) return '😣';
    if (_level <= 8) return '😫';
    return '😱';
  }

  String get _label {
    if (_level <= 2) return 'Mild';
    if (_level <= 4) return 'Moderate';
    if (_level <= 6) return 'Moderate';
    if (_level <= 8) return 'Severe';
    return 'Critical';
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final pos = details.localPosition;
    var angle = math.atan2(pos.dy - center.dy, pos.dx - center.dx);

    // Normalize angle to 0..2π
    if (angle < 0) angle += 2 * math.pi;

    // Map angle onto 0–10 scale within our arc
    // Arc: 210° → 330° (going counter-clockwise when viewed normally)
    // We remap: startAngle=210°, endAngle=330° (clockwise sweep of 120°)
    double startDeg = 210;
    double endDeg = 330;
    double angleDeg = angle * 180 / math.pi;
    if (angleDeg < startDeg - 10) angleDeg += 360;
    double fraction = ((angleDeg - startDeg) / (endDeg - startDeg)).clamp(
      0.0,
      1.0,
    );
    setState(() => _level = (fraction * 10).round().clamp(0, 10));
  }

  void _next() {
    final updated = widget.data.copyWith(painLevel: _level);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TimelineScreen(data: updated)),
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
            const Spacer(),
            Text(
              'How intense is the pain?',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),
            _buildDial(),
            const SizedBox(height: 20),
            Text(
              'Drag the ring to set your pain level',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 13,
              ),
            ),
            const Spacer(),
            _buildNextButton(),
            const SizedBox(height: 16),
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
              children: List.generate(5, (i) {
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i <= 1 ? _primary : _primary.withOpacity(0.2),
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

  Widget _buildDial() {
    const double dialSize = 260.0;
    return GestureDetector(
      onPanUpdate: (d) => _onPanUpdate(d, const Size(dialSize, dialSize)),
      child: SizedBox(
        width: dialSize,
        height: dialSize,
        child: CustomPaint(
          painter: _DialPainter(level: _level, color: _dialColor),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_emoji, style: const TextStyle(fontSize: 44)),
                const SizedBox(height: 6),
                Text(
                  '$_level',
                  style: TextStyle(
                    color: _dialColor,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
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

// ── Dial painter ─────────────────────────────────────────────────────────────
class _DialPainter extends CustomPainter {
  final int level;
  final Color color;

  const _DialPainter({required this.level, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    // Track background
    final trackPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round;

    // Active arc
    final arcPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round;

    const startAngle = 150 * math.pi / 180; // 150° from positive x-axis
    const totalSweep = 240 * math.pi / 180; // 240° sweep

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Draw background arc
    canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);

    // Draw filled arc
    final filled = totalSweep * (level / 10);
    canvas.drawArc(rect, startAngle, filled, false, arcPaint);

    // Draw handle dot
    final handleAngle = startAngle + filled;
    final handleX = center.dx + radius * math.cos(handleAngle);
    final handleY = center.dy + radius * math.sin(handleAngle);

    canvas.drawCircle(Offset(handleX, handleY), 12, Paint()..color = color);
    canvas.drawCircle(
      Offset(handleX, handleY),
      6,
      Paint()..color = Colors.white,
    );

    // Draw tick marks
    for (int i = 0; i <= 10; i++) {
      final tickAngle = startAngle + (totalSweep * i / 10);
      final inner = radius - 18;
      final outer = radius - 8;
      canvas.drawLine(
        Offset(
          center.dx + inner * math.cos(tickAngle),
          center.dy + inner * math.sin(tickAngle),
        ),
        Offset(
          center.dx + outer * math.cos(tickAngle),
          center.dy + outer * math.sin(tickAngle),
        ),
        Paint()
          ..color = Colors.white.withOpacity(0.25)
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.level != level || old.color != color;
}
