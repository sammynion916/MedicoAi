import 'package:flutter/material.dart';
import 'symptom_data.dart';
import 'diagnosis.dart';
import 'screen1_body_map.dart';

class ResultScreen extends StatelessWidget {
  final SymptomData data;
  final Diagnosis diagnosis;

  const ResultScreen({super.key, required this.data, required this.diagnosis});

  static const Color _bg = Color(0xFF0D1F1A);
  static const Color _primary = Color(0xFF1D9E75);

  Color get _severityColor {
    switch (diagnosis.severity) {
      case 'low':
        return const Color(0xFF1D9E75);
      case 'medium':
        return const Color(0xFFEF9F27);
      case 'high':
        return const Color(0xFFE24B4A);
      default:
        return const Color(0xFFEF9F27);
    }
  }

  String get _severityLabel {
    switch (diagnosis.severity) {
      case 'low':
        return 'Manageable at Home';
      case 'medium':
        return 'Monitor Closely';
      case 'high':
        return 'Seek Care Soon';
      default:
        return 'Monitor Closely';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            SliverToBoxAdapter(child: _buildConditionCard()),
            SliverToBoxAdapter(child: _buildRemediesCard()),
            SliverToBoxAdapter(child: _buildWatchForCard()),
            if (diagnosis.needsDoctor)
              SliverToBoxAdapter(child: _buildDoctorCard()),
            SliverToBoxAdapter(child: _buildStartOver(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
          const Text(
            'Your Results',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _severityColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _severityColor.withOpacity(0.3)),
            ),
            child: Text(
              _severityLabel,
              style: TextStyle(
                color: _severityColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionCard() {
    return _card(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_hospital_outlined, color: _primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Possible Condition',
                style: TextStyle(
                  color: _primary,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            diagnosis.condition,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            diagnosis.summary,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemediesCard() {
    return _card(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_outlined, color: _primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Home Remedies',
                style: TextStyle(
                  color: _primary,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...diagnosis.homeRemedies.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${e.key + 1}',
                      style: TextStyle(
                        color: _primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      e.value,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                        height: 1.5,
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

  Widget _buildWatchForCard() {
    return _card(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                color: Color(0xFFEF9F27),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'See a Doctor If...',
                style: TextStyle(
                  color: Color(0xFFEF9F27),
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...diagnosis.seeDoctorIf.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('⚠️ ', style: TextStyle(fontSize: 13)),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 14,
                        height: 1.5,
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

  Widget _buildDoctorCard() {
    return _card(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      borderColor: const Color(0xFFE24B4A).withOpacity(0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.medical_services_outlined,
                color: Color(0xFFE24B4A),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Professional Care Recommended',
                style: TextStyle(
                  color: Color(0xFFE24B4A),
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (diagnosis.doctorReason != null)
            Text(
              diagnosis.doctorReason!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.75),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          if (diagnosis.doctorType != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A3040),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF378ADD).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    color: Color(0xFF378ADD),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recommended Specialist',
                        style: TextStyle(
                          color: Color(0xFF378ADD),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        diagnosis.doctorType!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStartOver(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: OutlinedButton(
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => BodyMapScreen(data: SymptomData()),
              ),
              (route) => false,
            );
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: _primary,
            side: BorderSide(color: _primary.withOpacity(0.4)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text(
            'Start New Consultation',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsets? margin,
    Color? borderColor,
  }) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF142420),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? _primary.withOpacity(0.12)),
      ),
      child: child,
    );
  }
}
