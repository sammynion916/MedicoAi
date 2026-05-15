import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'symptom_data.dart';
import 'diagnosis.dart';
import 'services/claude_service.dart';
import 'result_screen.dart';

class ConfidenceScreen extends StatefulWidget {
  final SymptomData data;
  const ConfidenceScreen({super.key, required this.data});

  @override
  State<ConfidenceScreen> createState() => _ConfidenceScreenState();
}

class _ConfidenceScreenState extends State<ConfidenceScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bg = Color(0xFF0D1F1A);
  static const Color _primary = Color(0xFF1D9E75);

  late AnimationController _ringController;
  late Animation<double> _ringAnim;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _ringAnim = Tween<double>(
      begin: 0,
      end: widget.data.confidenceScore / 100,
    ).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOut));
    _ringController.forward();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  Color _ringColor(int score) {
    if (score < 60) return const Color(0xFFE24B4A);
    if (score < 80) return const Color(0xFFEF9F27);
    return _primary;
  }

  Future<void> _analyze() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final diagnosis = await ClaudeService.analyze(widget.data);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(data: widget.data, diagnosis: diagnosis),
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final score = widget.data.confidenceScore;
    final canAnalyze = score >= 70;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            const Spacer(),
            _buildRing(score),
            const SizedBox(height: 32),
            _buildSummaryChips(),
            const SizedBox(height: 20),
            if (score < 70) _buildWarningBanner(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Color(0xFFE24B4A),
                    fontSize: 13,
                  ),
                ),
              ),
            const Spacer(),
            _buildAnalyzeButton(canAnalyze),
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
              children: List.generate(
                5,
                (i) => Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.favorite, color: _primary, size: 20),
        ],
      ),
    );
  }

  Widget _buildRing(int score) {
    return AnimatedBuilder(
      animation: _ringAnim,
      builder: (context, _) {
        final current = (_ringAnim.value * 100).round();
        final color = _ringColor(score);
        return SizedBox(
          width: 220,
          height: 220,
          child: CustomPaint(
            painter: _RingPainter(progress: _ringAnim.value, color: color),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$current%',
                    style: TextStyle(
                      color: color,
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'AI Confidence',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // ECG pulse icon (simplified)
                  Icon(
                    Icons.monitor_heart_outlined,
                    color: color.withOpacity(0.7),
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryChips() {
    final chips = <_ChipData>[];

    for (final zone in widget.data.selectedZones) {
      chips.add(_ChipData('📍 $zone', const Color(0xFF2A1F2A)));
    }
    if (widget.data.painLevel > 0) {
      chips.add(
        _ChipData(
          '🔥 Pain ${widget.data.painLevel}/10',
          const Color(0xFF2A1A10),
        ),
      );
    }
    if (widget.data.duration.isNotEmpty) {
      chips.add(
        _ChipData('🕐 ${widget.data.duration}', const Color(0xFF1A1A2A)),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children:
          chips.map((c) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Text(
                c.label,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildWarningBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEF9F27).withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEF9F27).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFEF9F27), size: 18),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Add more detail for better results',
                style: TextStyle(color: Color(0xFFEF9F27), fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyzeButton(bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: (enabled && !_isLoading) ? _analyze : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: enabled ? _primary : const Color(0xFF1A2E28),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF1A2E28),
            disabledForegroundColor: Colors.white38,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 0,
          ),
          child:
              _isLoading
                  ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                  : const Text(
                    '✨  Analyze Symptoms',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
        ),
      ),
    );
  }
}

// ── Ring painter ──────────────────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = Colors.white.withOpacity(0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12,
    );

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

class _ChipData {
  final String label;
  final Color bg;
  const _ChipData(this.label, this.bg);
}
