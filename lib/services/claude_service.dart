import '../diagnosis.dart';
import '../symptom_data.dart';

/// NOTE: This is a compile-safe stub.
/// Replace with a real Claude/OpenAI integration when API keys & backend exist.
class ClaudeService {
  static Future<Diagnosis> analyze(SymptomData data) async {
    // Basic deterministic heuristic to keep UI functional.
    final hasZones = data.selectedZones.isNotEmpty;
    final hasTriggers = data.triggers.entries.any((e) => e.value);
    final pain = data.painLevel;

    final severity =
        (pain >= 8)
            ? 'high'
            : (pain >= 4)
            ? 'medium'
            : 'low';

    final needsDoctor = severity == 'high';

    final homeRemedies = <String>[
      'Rest and stay hydrated.',
      if (hasZones) 'Apply gentle care to the affected areas.',
      if (hasTriggers) 'Avoid the suspected triggers for the next 24–48 hours.',
      'Use over-the-counter options only as appropriate for you.',
    ];

    final seeDoctorIf = <String>[
      'Symptoms worsen or don\'t improve within 24–48 hours.',
      'New alarming symptoms appear (e.g., high fever, severe swelling).',
      if (needsDoctor) 'Pain is severe or persistent despite basic measures.',
    ];

    return Diagnosis(
      severity: severity,
      condition: 'Uncertain—based on provided symptoms',
      summary:
          hasZones
              ? 'Your reported body zones suggest a localized issue. This is not a diagnosis.'
              : 'Limited input was provided. This is not a diagnosis.',
      homeRemedies: homeRemedies,
      seeDoctorIf: seeDoctorIf,
      needsDoctor: needsDoctor,
      doctorReason:
          needsDoctor
              ? 'Your pain level and reported pattern suggest you may need professional evaluation.'
              : null,
      doctorType: needsDoctor ? 'Primary Care / Urgent Care' : null,
    );
  }
}
