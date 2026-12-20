class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String difficulty;
  final String description;
  final List<String> instructions;
  final String? imageUrl;
  final int defaultSets;
  final int defaultReps;
  final bool isFavorite;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.difficulty,
    required this.description,
    required this.instructions,
    this.imageUrl,
    this.defaultSets = 3,
    this.defaultReps = 12,
    this.isFavorite = false,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final rawInstructions = json['instructions'];
    final List<String> parsedInstructions = rawInstructions is List
        ? rawInstructions.map((e) => e.toString()).toList()
        : const [];

    return Exercise(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      muscleGroup: (json['muscleGroup'] ?? json['muscle_group'] ?? 'Genel')
          .toString(),
      equipment: (json['equipment'] ?? 'Vücut Ağırlığı').toString(),
      difficulty: (json['difficulty'] ?? 'Orta').toString(),
      description: (json['description'] ?? '').toString(),
      instructions: parsedInstructions,
      imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString(),
      defaultSets: (json['defaultSets'] as num?)?.toInt() ?? 3,
      defaultReps: (json['defaultReps'] as num?)?.toInt() ?? 12,
      isFavorite: json['isFavorite'] == true || json['is_favorite'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      'difficulty': difficulty,
      'description': description,
      'instructions': instructions,
      'imageUrl': imageUrl,
      'defaultSets': defaultSets,
      'defaultReps': defaultReps,
      'isFavorite': isFavorite,
    };
  }

  Exercise copyWith({
    String? id,
    String? name,
    String? muscleGroup,
    String? equipment,
    String? difficulty,
    String? description,
    List<String>? instructions,
    String? imageUrl,
    int? defaultSets,
    int? defaultReps,
    bool? isFavorite,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      equipment: equipment ?? this.equipment,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      imageUrl: imageUrl ?? this.imageUrl,
      defaultSets: defaultSets ?? this.defaultSets,
      defaultReps: defaultReps ?? this.defaultReps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
