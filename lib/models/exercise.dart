import 'exercise_category.dart';

/// Egzersiz kütüphanesi ve wger REST API (`/exerciseinfo/`) kayıtlarını
/// temsil eden null-güvenli veri modeli.
class Exercise {
  final String id;
  final int? apiId;
  final String name;
  final int? categoryId;
  final String muscleGroup;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String equipment;
  final List<String> equipmentList;
  final String difficulty;
  final String description;
  final List<String> instructions;
  final String? imageUrl;
  final List<String> imageUrls;
  final String? licenseAuthor;
  final int defaultSets;
  final int defaultReps;
  final bool isFavorite;

  const Exercise({
    required this.id,
    this.apiId,
    required this.name,
    this.categoryId,
    required this.muscleGroup,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    required this.equipment,
    this.equipmentList = const [],
    required this.difficulty,
    required this.description,
    required this.instructions,
    this.imageUrl,
    this.imageUrls = const [],
    this.licenseAuthor,
    this.defaultSets = 3,
    this.defaultReps = 12,
    this.isFavorite = false,
  });

  /// wger REST API (`/api/v2/exerciseinfo/` ve `/api/v2/exerciseinfo/{id}/`)
  /// JSON yanıtını güvenli biçimde [Exercise] nesnesine dönüştürür.
  factory Exercise.fromWgerJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedApiId =
        rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
    final String safeId = parsedApiId?.toString() ??
        (json['uuid']?.toString().isNotEmpty == true
            ? json['uuid'].toString()
            : DateTime.now().microsecondsSinceEpoch.toString());

    // Kategori bilgisi
    int? categoryId;
    String categoryLabel = 'Genel';
    final rawCategory = json['category'];
    if (rawCategory is Map<String, dynamic>) {
      final cat = ExerciseCategory.fromJson(rawCategory);
      categoryId = cat.id > 0 ? cat.id : null;
      categoryLabel = cat.displayName;
    } else if (rawCategory is String && rawCategory.trim().isNotEmpty) {
      categoryLabel = ExerciseCategory.translateName(rawCategory);
    }

    // Dil çevirileri: Önce Türkçe (16), yoksa İngilizce (2), yoksa ilk geçerli kayıt
    final translations = _asMapList(json['translations']);
    Map<String, dynamic>? selectedTranslation =
        _pickTranslation(translations, preferredLanguageId: 16) ??
            _pickTranslation(translations, preferredLanguageId: 2) ??
            _firstValidTranslation(translations);

    final String rawName =
        (selectedTranslation?['name'] ?? json['name'] ?? '').toString().trim();
    final String safeName =
        rawName.isNotEmpty ? rawName : 'Egzersiz #$safeId';

    final String rawDescriptionHtml =
        (selectedTranslation?['description'] ?? json['description'] ?? '')
            .toString();
    final String rawDescriptionSource =
        (selectedTranslation?['description_source'] ?? '').toString();

    final String cleanedDescription = _extractCleanDescription(
      rawHtml: rawDescriptionHtml,
      rawSource: rawDescriptionSource,
    );
    final List<String> parsedInstructions = _extractInstructions(
      rawHtml: rawDescriptionHtml,
      cleanedDescription: cleanedDescription,
    );

    // Birincil ve ikincil kaslar
    final primaryMuscles = _extractMuscleNames(_asMapList(json['muscles']));
    final secondaryMuscles =
        _extractMuscleNames(_asMapList(json['muscles_secondary']));

    // Ekipmanlar
    final equipmentItems = _asMapList(json['equipment'])
        .map((e) => (e['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .map(_translateEquipment)
        .toList();
    final String equipmentLabel = equipmentItems.isEmpty
        ? 'Vücut Ağırlığı'
        : equipmentItems.join(', ');

    // Görseller (önce is_main=true olan görsel seçilir)
    final imageItems = _asMapList(json['images']);
    final List<String> parsedImageUrls = [];
    String? mainImageUrl;

    for (final img in imageItems) {
      final String? resolved = _resolveImageUrl(img);
      if (resolved == null) continue;
      if (img['is_main'] == true && mainImageUrl == null) {
        mainImageUrl = resolved;
        parsedImageUrls.insert(0, resolved);
      } else {
        parsedImageUrls.add(resolved);
      }
    }
    mainImageUrl ??= parsedImageUrls.isNotEmpty ? parsedImageUrls.first : null;

    // Ekipman ve hedef kas sayısına göre seviye etiketi
    final String derivedDifficulty = _deriveDifficulty(
      equipmentItems: equipmentItems,
      primaryCount: primaryMuscles.length,
    );

    final String? author = json['license_author']?.toString().trim();

    return Exercise(
      id: safeId,
      apiId: parsedApiId,
      name: safeName,
      categoryId: categoryId,
      muscleGroup: categoryLabel,
      primaryMuscles: primaryMuscles,
      secondaryMuscles: secondaryMuscles,
      equipment: equipmentLabel,
      equipmentList: equipmentItems,
      difficulty: derivedDifficulty,
      description: cleanedDescription.isNotEmpty
          ? cleanedDescription
          : '$categoryLabel kas grubunu hedefleyen $equipmentLabel egzersizi.',
      instructions: parsedInstructions,
      imageUrl: mainImageUrl,
      imageUrls: parsedImageUrls,
      licenseAuthor: (author != null && author.isNotEmpty) ? author : null,
      defaultSets: categoryLabel == 'Kardiyo' ? 1 : 3,
      defaultReps: categoryLabel == 'Kardiyo' ? 20 : 12,
      isFavorite: json['isFavorite'] == true || json['is_favorite'] == true,
    );
  }

  /// Hem düz uygulama JSON yapısını hem de wger REST API JSON yapısını destekler.
  factory Exercise.fromJson(Map<String, dynamic> json) {
    if (json['translations'] is List || json['category'] is Map) {
      return Exercise.fromWgerJson(json);
    }

    final rawInstructions = json['instructions'];
    final List<String> parsedInstructions = rawInstructions is List
        ? rawInstructions.map((e) => e.toString()).toList()
        : const [];

    final rawImageUrls = json['imageUrls'];
    final List<String> parsedImageUrls = rawImageUrls is List
        ? rawImageUrls.map((e) => e.toString()).toList()
        : const [];

    final rawPrimary = json['primaryMuscles'];
    final List<String> parsedPrimary = rawPrimary is List
        ? rawPrimary.map((e) => e.toString()).toList()
        : const [];

    final rawSecondary = json['secondaryMuscles'];
    final List<String> parsedSecondary = rawSecondary is List
        ? rawSecondary.map((e) => e.toString()).toList()
        : const [];

    final rawEquipList = json['equipmentList'];
    final List<String> parsedEquipList = rawEquipList is List
        ? rawEquipList.map((e) => e.toString()).toList()
        : const [];

    final String idStr = (json['id'] ?? '').toString();
    final int? parsedApiId = (json['apiId'] as num?)?.toInt() ??
        int.tryParse(idStr);

    return Exercise(
      id: idStr,
      apiId: parsedApiId,
      name: (json['name'] ?? '').toString(),
      categoryId: (json['categoryId'] as num?)?.toInt(),
      muscleGroup: (json['muscleGroup'] ?? json['muscle_group'] ?? 'Genel')
          .toString(),
      primaryMuscles: parsedPrimary,
      secondaryMuscles: parsedSecondary,
      equipment: (json['equipment'] ?? 'Vücut Ağırlığı').toString(),
      equipmentList: parsedEquipList,
      difficulty: (json['difficulty'] ?? 'Orta').toString(),
      description: (json['description'] ?? '').toString(),
      instructions: parsedInstructions,
      imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString(),
      imageUrls: parsedImageUrls,
      licenseAuthor: json['licenseAuthor']?.toString(),
      defaultSets: (json['defaultSets'] as num?)?.toInt() ?? 3,
      defaultReps: (json['defaultReps'] as num?)?.toInt() ?? 12,
      isFavorite: json['isFavorite'] == true || json['is_favorite'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'apiId': apiId,
      'name': name,
      'categoryId': categoryId,
      'muscleGroup': muscleGroup,
      'primaryMuscles': primaryMuscles,
      'secondaryMuscles': secondaryMuscles,
      'equipment': equipment,
      'equipmentList': equipmentList,
      'difficulty': difficulty,
      'description': description,
      'instructions': instructions,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'licenseAuthor': licenseAuthor,
      'defaultSets': defaultSets,
      'defaultReps': defaultReps,
      'isFavorite': isFavorite,
    };
  }

  Exercise copyWith({
    String? id,
    int? apiId,
    String? name,
    int? categoryId,
    String? muscleGroup,
    List<String>? primaryMuscles,
    List<String>? secondaryMuscles,
    String? equipment,
    List<String>? equipmentList,
    String? difficulty,
    String? description,
    List<String>? instructions,
    String? imageUrl,
    List<String>? imageUrls,
    String? licenseAuthor,
    int? defaultSets,
    int? defaultReps,
    bool? isFavorite,
  }) {
    return Exercise(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      equipment: equipment ?? this.equipment,
      equipmentList: equipmentList ?? this.equipmentList,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      licenseAuthor: licenseAuthor ?? this.licenseAuthor,
      defaultSets: defaultSets ?? this.defaultSets,
      defaultReps: defaultReps ?? this.defaultReps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  static List<Map<String, dynamic>> _asMapList(Object? raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  static Map<String, dynamic>? _pickTranslation(
    List<Map<String, dynamic>> translations, {
    required int preferredLanguageId,
  }) {
    for (final item in translations) {
      final lang = item['language'];
      final int? langId =
          lang is int ? lang : int.tryParse(lang?.toString() ?? '');
      final name = (item['name'] ?? '').toString().trim();
      if (langId == preferredLanguageId && name.isNotEmpty) {
        return item;
      }
    }
    return null;
  }

  static Map<String, dynamic>? _firstValidTranslation(
    List<Map<String, dynamic>> translations,
  ) {
    for (final item in translations) {
      final name = (item['name'] ?? '').toString().trim();
      if (name.isNotEmpty) return item;
    }
    return null;
  }

  static List<String> _extractMuscleNames(
    List<Map<String, dynamic>> muscles,
  ) {
    final result = <String>[];
    for (final m in muscles) {
      final en = (m['name_en'] ?? '').toString().trim();
      final latin = (m['name'] ?? '').toString().trim();
      final chosen = en.isNotEmpty ? en : latin;
      if (chosen.isNotEmpty && !result.contains(chosen)) {
        result.add(chosen);
      }
    }
    return result;
  }

  static String _translateEquipment(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('none') || lower.contains('bodyweight')) {
      return 'Vücut Ağırlığı';
    }
    if (lower == 'gym mat') return 'Egzersiz Matı';
    if (lower == 'pull-up bar') return 'Barfiks Demiri';
    if (lower == 'cable machine') return 'Kablo / Makine';
    if (lower == 'resistance band') return 'Direnç Bandı';
    if (lower == 'incline bench') return 'Eğimli Sehpa';
    if (lower == 'bench') return 'Sehpa';
    return raw;
  }

  static String? _resolveImageUrl(Map<String, dynamic> imageObj) {
    String? url;
    final thumbnails = imageObj['thumbnails'];
    if (thumbnails is Map<String, dynamic>) {
      final medium = thumbnails['medium']?.toString().trim();
      final small = thumbnails['small']?.toString().trim();
      if (medium != null && medium.isNotEmpty) {
        url = medium;
      } else if (small != null && small.isNotEmpty) {
        url = small;
      }
    }
    url ??= imageObj['image']?.toString().trim();
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('/')) {
      return 'https://wger.de$url';
    }
    return url;
  }

  static String _deriveDifficulty({
    required List<String> equipmentItems,
    required int primaryCount,
  }) {
    if (equipmentItems.isEmpty ||
        equipmentItems.every((e) => e == 'Vücut Ağırlığı' || e == 'Egzersiz Matı')) {
      return 'Başlangıç';
    }
    if (equipmentItems.any((e) => e == 'Barbell' || e == 'Barfiks Demiri') ||
        primaryCount >= 3) {
      return 'İleri';
    }
    return 'Orta';
  }

  static String _extractCleanDescription({
    required String rawHtml,
    required String rawSource,
  }) {
    final base = rawHtml.trim().isNotEmpty ? rawHtml : rawSource;
    if (base.trim().isEmpty) return '';
    return _stripHtml(base);
  }

  static List<String> _extractInstructions({
    required String rawHtml,
    required String cleanedDescription,
  }) {
    // Önce HTML <li> adımlarını ayıkla
    final liMatches = RegExp(
      r'<li[^>]*>(.*?)</li>',
      caseSensitive: false,
      dotAll: true,
    ).allMatches(rawHtml);

    if (liMatches.isNotEmpty) {
      final steps = liMatches
          .map((m) => _stripHtml(m.group(1) ?? ''))
          .where((s) => s.isNotEmpty)
          .toList();
      if (steps.isNotEmpty) return steps;
    }

    if (cleanedDescription.isEmpty) {
      return const [];
    }

    final lines = cleanedDescription
        .split(RegExp(r'\n+'))
        .map((line) => line.replaceFirst(RegExp(r'^\s*\d+[.)]\s*'), '').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return lines.length > 1 ? lines : [cleanedDescription];
  }

  static String _stripHtml(String input) {
    var text = input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(p|li|div|h\d)>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ');

    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—');

    final lines = text
        .split('\n')
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .toList();

    return lines.join('\n');
  }
}
