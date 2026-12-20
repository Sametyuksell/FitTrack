class WorkoutLog {
  final String id;
  final String title;
  final String muscleGroup;
  final int sets;
  final int reps;
  final double weight;
  final String notes;
  final bool isCompleted;
  final DateTime date;

  const WorkoutLog({
    required this.id,
    required this.title,
    this.muscleGroup = 'Genel',
    required this.sets,
    required this.reps,
    required this.weight,
    this.notes = '',
    this.isCompleted = false,
    required this.date,
  });

  double get totalVolume => sets * reps * (weight > 0 ? weight : 0);

  factory WorkoutLog.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    DateTime parsedDate;
    if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return WorkoutLog(
      id: (json['id'] ?? DateTime.now().millisecondsSinceEpoch).toString(),
      title: (json['title'] ?? '').toString(),
      muscleGroup: (json['muscleGroup'] ?? json['muscle_group'] ?? 'Genel')
          .toString(),
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      reps: (json['reps'] as num?)?.toInt() ?? 12,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      notes: (json['notes'] ?? '').toString(),
      isCompleted: json['isCompleted'] == true || json['is_completed'] == true,
      date: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'muscleGroup': muscleGroup,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'notes': notes,
      'isCompleted': isCompleted,
      'date': date.toIso8601String(),
    };
  }

  /// AddEditWorkoutScreen form verileriyle uyumlu Map dönüşümü.
  factory WorkoutLog.fromFormMap(
    Map<String, dynamic> map, {
    String? id,
    String muscleGroup = 'Genel',
    DateTime? date,
  }) {
    return WorkoutLog(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: (map['title'] ?? '').toString(),
      muscleGroup: (map['muscleGroup'] ?? muscleGroup).toString(),
      sets: (map['sets'] as num?)?.toInt() ?? 3,
      reps: (map['reps'] as num?)?.toInt() ?? 12,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      notes: (map['notes'] ?? '').toString(),
      isCompleted: map['isCompleted'] == true,
      date: date ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFormMap() {
    return {
      'title': title,
      'muscleGroup': muscleGroup,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'notes': notes,
      'isCompleted': isCompleted,
    };
  }

  WorkoutLog copyWith({
    String? id,
    String? title,
    String? muscleGroup,
    int? sets,
    int? reps,
    double? weight,
    String? notes,
    bool? isCompleted,
    DateTime? date,
  }) {
    return WorkoutLog(
      id: id ?? this.id,
      title: title ?? this.title,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
    );
  }
}
