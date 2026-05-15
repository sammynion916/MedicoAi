import 'package:flutter/material.dart';
import 'symptom_data.dart';
import 'screen2_pain_dial.dart';

class BodyMapScreen extends StatefulWidget {
  final SymptomData data;
  const BodyMapScreen({super.key, required this.data});

  @override
  State<BodyMapScreen> createState() => _BodyMapScreenState();
}

class _BodyMapScreenState extends State<BodyMapScreen> {
  bool _isFront = true;
  late List<String> _selected;

  static const Color _bg = Color(0xFF0D1F1A);
  static const Color _primary = Color(0xFF1D9E75);
  static const Color _zoneIdle = Color(0xFF1A3530);
  static const Color _zoneBorder = Color(0xFF1D9E75);

  // Body zones with their relative positions (x%, y%) on a 220x420 canvas
  final List<_Zone> _frontZones = [
    _Zone('Head', 0.5, 0.08),
    _Zone('Chest', 0.5, 0.25),
    _Zone('Abdomen', 0.5, 0.42),
    _Zone('Left Arm', 0.22, 0.30),
    _Zone('Right Arm', 0.78, 0.30),
    _Zone('Left Leg', 0.38, 0.70),
    _Zone('Right Leg', 0.62, 0.70),
  ];

  final List<_Zone> _backZones = [
    _Zone('Head (Back)', 0.5, 0.08),
    _Zone('Upper Back', 0.5, 0.23),
    _Zone('Lower Back', 0.5, 0.40),
    _Zone('Left Shoulder', 0.22, 0.18),
    _Zone('Right Shoulder', 0.78, 0.18),
    _Zone('Left Leg (Back)', 0.38, 0.70),
    _Zone('Right Leg (Back)', 0.62, 0.70),
  ];

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.data.selectedZones);
  }

  List<_Zone> get _zones => _isFront ? _frontZones : _backZones;

  void _toggleZone(String name) {
    setState(() {
      if (_selected.contains(name)) {
        _selected.remove(name);
      } else {
        _selected.add(name);
      }
    });
  }

  void _next() {
    final updated = widget.data.copyWith(selectedZones: _selected);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PainDialScreen(data: updated)),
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
            const SizedBox(height: 8),
            _buildToggle(),
            const SizedBox(height: 4),
            Text(
              'Tap a zone to mark it',
              style: TextStyle(color: _primary.withOpacity(0.7), fontSize: 13),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildBodyCanvas()),
            _buildChips(),
            const SizedBox(height: 12),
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
          // Progress bar (step 1 of 5)
          Expanded(
            child: Row(
              children: List.generate(5, (i) {
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i == 0 ? _primary : _primary.withOpacity(0.2),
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
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _next,
            child: Text(
              'Skip',
              style: TextStyle(color: _primary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 100),
      decoration: BoxDecoration(
        color: const Color(0xFF142420),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _primary.withOpacity(0.3)),
      ),
      child: Row(
        children:
            ['Front', 'Back'].map((label) {
              final active = (label == 'Front') == _isFront;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isFront = label == 'Front'),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? _primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: TextStyle(
                        color:
                            active ? Colors.white : _primary.withOpacity(0.6),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildBodyCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            // Simple body silhouette using CustomPainter
            CustomPaint(size: Size(w, h), painter: _BodyPainter()),
            // Zone tap targets
            ..._zones.map((zone) {
              final isSelected = _selected.contains(zone.name);
              return Positioned(
                left: zone.xRatio * w - 44,
                top: zone.yRatio * h - 22,
                child: GestureDetector(
                  onTap: () => _toggleZone(zone.name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 88,
                    height: 44,
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? _primary.withOpacity(0.35)
                              : _zoneIdle.withOpacity(0.5),
                      border: Border.all(
                        color:
                            isSelected
                                ? _primary
                                : _zoneBorder.withOpacity(0.3),
                        width: isSelected ? 1.5 : 1,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      zone.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color:
                            isSelected
                                ? Colors.white
                                : _primary.withOpacity(0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildChips() {
    if (_selected.isEmpty) return const SizedBox(height: 20);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children:
            _selected.map((zone) {
              return Chip(
                label: Text(
                  zone,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: const Color(0xFF1A3530),
                side: BorderSide(color: _primary.withOpacity(0.4)),
                deleteIcon: const Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.white54,
                ),
                onDeleted: () => _toggleZone(zone),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              );
            }).toList(),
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

// ── Simple body silhouette painter ──────────────────────────────────────────
class _BodyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFF1D9E75).withOpacity(0.12)
          ..style = PaintingStyle.fill;
    final borderPaint =
        Paint()
          ..color = const Color(0xFF1D9E75).withOpacity(0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    final cx = size.width / 2;

    void ellipse(double cx, double cy, double rx, double ry) {
      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: rx * 2,
        height: ry * 2,
      );
      canvas.drawOval(rect, paint);
      canvas.drawOval(rect, borderPaint);
    }

    // Head
    ellipse(cx, size.height * 0.08, 28, 32);
    // Torso
    ellipse(cx, size.height * 0.33, 48, 75);
    // Left arm
    ellipse(cx - 70, size.height * 0.30, 20, 65);
    // Right arm
    ellipse(cx + 70, size.height * 0.30, 20, 65);
    // Left leg
    ellipse(cx - 28, size.height * 0.70, 22, 80);
    // Right leg
    ellipse(cx + 28, size.height * 0.70, 22, 80);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Zone data ────────────────────────────────────────────────────────────────
class _Zone {
  final String name;
  final double xRatio;
  final double yRatio;
  const _Zone(this.name, this.xRatio, this.yRatio);
}
