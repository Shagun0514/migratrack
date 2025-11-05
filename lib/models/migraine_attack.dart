class MigraineAttack {
  final DateTime date;
  final Map<String, int> symptoms; // e.g., {'Nausea': 2, 'Photophobia': 1}

  MigraineAttack({
    required this.date,
    required this.symptoms,
  });

  // Helper to get severity of a specific symptom
  int getSymptomSeverity(String symptomName) {
    return symptoms[symptomName] ?? 0;
  }
}