class SymptomData {
  List<String> selectedZones;
  int painLevel;
  String duration;
  Map<String, bool> triggers;

  SymptomData({
    this.selectedZones = const [],
    this.painLevel = 0,
    this.duration = 'Today',
    this.triggers = const {},
  });

  SymptomData copyWith({
    List<String>? selectedZones,
    int? painLevel,
    String? duration,
    Map<String, bool>? triggers,
  }) {
    return SymptomData(
      selectedZones: selectedZones ?? this.selectedZones,
      painLevel: painLevel ?? this.painLevel,
      duration: duration ?? this.duration,
      triggers: triggers ?? this.triggers,
    );
  }

  /// Confidence score 0–100 based on how much data was provided
  int get confidenceScore {
    int score = 0;
    if (selectedZones.isNotEmpty) score += 30;
    if (selectedZones.length > 1) score += 10;
    if (painLevel > 0) score += 25;
    if (duration != 'Today') score += 15;
    if (triggers.isNotEmpty) score += 20;
    return score.clamp(0, 100);
  }

  String toPrompt() {
    final zoneStr = selectedZones.join(', ');
    final triggerStr = triggers.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .join(', ');
    return '''
Patient symptom report:
- Affected body zones: $zoneStr
- Pain level: $painLevel/10
- Duration: $duration
- Possible triggers: ${triggerStr.isEmpty ? 'None reported' : triggerStr}
''';
  }
}
