class Diagnosis {
  /// One of: 'low', 'medium', 'high'
  final String severity;

  final String condition;
  final String summary;

  final List<String> homeRemedies;
  final List<String> seeDoctorIf;

  final bool needsDoctor;
  final String? doctorReason;
  final String? doctorType;

  const Diagnosis({
    required this.severity,
    required this.condition,
    required this.summary,
    required this.homeRemedies,
    required this.seeDoctorIf,
    required this.needsDoctor,
    this.doctorReason,
    this.doctorType,
  });
}
