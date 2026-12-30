/// wger REST API `/exercisecategory/` endpoint'inden dönen kas grubu
/// kategorisini temsil eden veri modeli.
class ExerciseCategory {
  final int id;
  final String name;
  final String displayName;

  const ExerciseCategory({
    required this.id,
    required this.name,
    required this.displayName,
  });

  static const Map<String, String> _turkishLabels = {
    'Abs': 'Karın',
    'Arms': 'Kol',
    'Back': 'Sırt',
    'Calves': 'Baldır',
    'Cardio': 'Kardiyo',
    'Chest': 'Göğüs',
    'Legs': 'Bacak',
    'Shoulders': 'Omuz',
  };

  static String translateName(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return 'Genel';
    return _turkishLabels[trimmed] ?? trimmed;
  }

  factory ExerciseCategory.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? 0;
    final rawName = (json['name'] ?? 'Genel').toString().trim();
    final safeName = rawName.isEmpty ? 'Genel' : rawName;

    return ExerciseCategory(
      id: parsedId,
      name: safeName,
      displayName: translateName(safeName),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
    };
  }
}
