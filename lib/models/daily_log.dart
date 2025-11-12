class DailyLog {
  final DateTime date;
  final double waterIntake;
  final double sleepHours;
  final bool hadCaffeine;
  final bool hadAlcohol;
  final bool didExercise;

  DailyLog({
    required this.date,
    required this.waterIntake,
    required this.sleepHours,
    required this.hadCaffeine,
    required this.hadAlcohol,
    required this.didExercise,
  });

  // A factory to create a "default" log for a new day
  factory DailyLog.defaults(DateTime date) {
    return DailyLog(
      date: date,
      waterIntake: 0.0,
      sleepHours: 0.0,
      hadCaffeine: false,
      hadAlcohol: false,
      didExercise: false,
    );
  }

  // Helper method to create a copy of this log with updated values
  DailyLog copyWith({
    double? waterIntake,
    double? sleepHours,
    bool? hadCaffeine,
    bool? hadAlcohol,
    bool? didExercise,
  }) {
    return DailyLog(
      date: this.date,
      waterIntake: waterIntake ?? this.waterIntake,
      sleepHours: sleepHours ?? this.sleepHours,
      hadCaffeine: hadCaffeine ?? this.hadCaffeine,
      hadAlcohol: hadAlcohol ?? this.hadAlcohol,
      didExercise: didExercise ?? this.didExercise,
    );
  }
}