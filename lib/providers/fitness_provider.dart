import 'package:flutter/foundation.dart';

import '../models/exercise.dart';
import '../models/exercise_category.dart';
import '../models/workout_log.dart';
import '../services/api_service.dart';
import '../services/mock_data_service.dart';
import '../utils/api_exception.dart';

enum ExerciseSortOption {
  defaultOrder,
  nameAsc,
  nameDesc,
  withImagesFirst,
}

class ChartBarEntry {
  final String label;
  final int count;
  final int totalSets;

  const ChartBarEntry({
    required this.label,
    required this.count,
    required this.totalSets,
  });
}

/// Uygulamanın wger REST API egzersiz kütüphanesi, kategoriler, favoriler,
/// antrenman kayıtları ve istatistik verilerini merkezi olarak yöneten
/// Provider (ChangeNotifier) sınıfı.
class FitnessProvider extends ChangeNotifier {
  final ApiService _apiService;
  final bool _ownsApiService;

  final List<ExerciseCategory> _categories = [];
  List<Exercise> _exercises = [];
  final Map<int?, ExercisePageResult> _categoryCache = {};
  final Map<String, Exercise> _favoritesById = {};
  final Map<int, Exercise> _detailCache = {};

  final List<WorkoutLog> _workoutLogs;
  final Map<String, int> _weeklyWaterMl;

  // API Liste & Sayfalama durumları
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasLoadedOnce = false;
  String? _errorMessage;
  int _totalApiCount = 0;
  bool _hasMore = false;
  int _nextOffset = 0;

  // API Detay durumları
  bool _isDetailLoading = false;
  String? _detailErrorMessage;
  Exercise? _selectedDetailExercise;

  // Arama, filtreleme ve sıralama
  String _searchQuery = '';
  int? _selectedCategoryId;
  String _selectedMuscleGroup = 'Tümü';
  bool _onlyFavorites = false;
  ExerciseSortOption _sortOption = ExerciseSortOption.defaultOrder;

  bool _isDisposed = false;

  FitnessProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService(),
        _ownsApiService = apiService == null,
        _workoutLogs =
            List<WorkoutLog>.from(MockDataService.getInitialWorkoutLogs()),
        _weeklyWaterMl =
            Map<String, int>.from(MockDataService.getWeeklyWaterHistoryMl());

  // --- Getter'lar ---

  List<ExerciseCategory> get categories => List.unmodifiable(_categories);
  List<Exercise> get exercises => List.unmodifiable(_exercises);
  List<WorkoutLog> get workoutLogs => List.unmodifiable(_workoutLogs);
  Map<String, int> get weeklyWaterMl => Map.unmodifiable(_weeklyWaterMl);

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String? get errorMessage => _errorMessage;
  int get totalApiCount => _totalApiCount;
  bool get hasMore => _hasMore;

  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;
  Exercise? get selectedDetailExercise => _selectedDetailExercise;

  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  String get selectedMuscleGroup => _selectedMuscleGroup;
  bool get onlyFavorites => _onlyFavorites;
  ExerciseSortOption get sortOption => _sortOption;

  List<Exercise> get favoriteExercises =>
      List.unmodifiable(_favoritesById.values);

  List<Exercise> get filteredExercises {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final source = _onlyFavorites ? _favoritesById.values : _exercises;

    final filtered = source.where((exercise) {
      final matchesCategory = !_onlyFavorites ||
          _selectedCategoryId == null ||
          exercise.categoryId == _selectedCategoryId ||
          exercise.muscleGroup == _selectedMuscleGroup;

      final matchesQuery = normalizedQuery.isEmpty ||
          exercise.name.toLowerCase().contains(normalizedQuery) ||
          exercise.muscleGroup.toLowerCase().contains(normalizedQuery) ||
          exercise.equipment.toLowerCase().contains(normalizedQuery) ||
          exercise.primaryMuscles
              .any((m) => m.toLowerCase().contains(normalizedQuery)) ||
          exercise.secondaryMuscles
              .any((m) => m.toLowerCase().contains(normalizedQuery));

      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sortOption) {
      case ExerciseSortOption.nameAsc:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case ExerciseSortOption.nameDesc:
        filtered.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case ExerciseSortOption.withImagesFirst:
        filtered.sort((a, b) {
          final aHas = a.imageUrl != null && a.imageUrl!.isNotEmpty ? 0 : 1;
          final bHas = b.imageUrl != null && b.imageUrl!.isNotEmpty ? 0 : 1;
          if (aHas != bHas) return aHas.compareTo(bHas);
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      case ExerciseSortOption.defaultOrder:
        break;
    }

    return filtered;
  }

  List<WorkoutLog> get todayWorkouts {
    final now = DateTime.now();
    return _workoutLogs.where((w) {
      return w.date.year == now.year &&
          w.date.month == now.month &&
          w.date.day == now.day;
    }).toList();
  }

  Exercise? getExerciseById(String id) {
    if (_selectedDetailExercise?.id == id) {
      return _selectedDetailExercise;
    }
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return _favoritesById[id];
  }

  bool isExerciseFavorite(String id) => _favoritesById.containsKey(id);

  // --- REST API Asenkron İşlemleri ---

  /// İlk açılışta veya yenilemede kategori ve egzersiz listesini wger API'den çeker.
  Future<void> loadInitialData({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (!forceRefresh && _hasLoadedOnce && _errorMessage == null) return;

    if (forceRefresh) {
      _categoryCache.clear();
    }

    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      if (_categories.isEmpty || forceRefresh) {
        final results = await Future.wait<Object>([
          _apiService.fetchCategories(),
          _apiService.fetchExercises(
            limit: 40,
            offset: 0,
            categoryId: _selectedCategoryId,
          ),
        ]);
        if (_isDisposed) return;

        final fetchedCategories = results[0] as List<ExerciseCategory>;
        final page = results[1] as ExercisePageResult;

        _categories
          ..clear()
          ..addAll(fetchedCategories);
        _applyPageResult(page, categoryKey: _selectedCategoryId);
      } else {
        final page = await _apiService.fetchExercises(
          limit: 40,
          offset: 0,
          categoryId: _selectedCategoryId,
        );
        if (_isDisposed) return;
        _applyPageResult(page, categoryKey: _selectedCategoryId);
      }

      _hasLoadedOnce = true;
    } catch (error) {
      if (_isDisposed) return;
      _errorMessage = ApiException.fromError(error).message;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  /// Kategori seçildiğinde sunucu taraflı `?category={id}` sorgusu gönderir.
  /// Daha önce çekilen kategoriler önbellekten sunularak gereksiz HTTP isteği önlenir.
  Future<void> selectCategory(
    ExerciseCategory? category, {
    bool forceRefresh = false,
  }) async {
    final int? targetId = category?.id;
    final String targetLabel = category?.displayName ?? 'Tümü';

    if (!forceRefresh &&
        _selectedCategoryId == targetId &&
        _errorMessage == null &&
        _hasLoadedOnce) {
      return;
    }

    _selectedCategoryId = targetId;
    _selectedMuscleGroup = targetLabel;
    _errorMessage = null;

    if (!forceRefresh && _categoryCache.containsKey(targetId)) {
      _applyPageResult(_categoryCache[targetId]!, categoryKey: targetId);
      _safeNotify();
      return;
    }

    _isLoading = true;
    _safeNotify();

    try {
      final page = await _apiService.fetchExercises(
        limit: 40,
        offset: 0,
        categoryId: targetId,
      );
      if (_isDisposed) return;
      // Kullanıcı istek tamamlanmadan başka kategori seçtiyse sonucu yok say
      if (_selectedCategoryId != targetId) return;

      _applyPageResult(page, categoryKey: targetId);
      _hasLoadedOnce = true;
    } catch (error) {
      if (_isDisposed) return;
      if (_selectedCategoryId != targetId) return;
      _errorMessage = ApiException.fromError(error).message;
    } finally {
      if (!_isDisposed && _selectedCategoryId == targetId) {
        _isLoading = false;
        _safeNotify();
      }
    }
  }

  /// Sayfalama (`offset`) ile mevcut kategori için daha fazla egzersiz yükler.
  Future<void> loadMoreExercises() async {
    if (_isLoading || _isLoadingMore || !_hasMore || _onlyFavorites) return;

    final int? requestCategoryId = _selectedCategoryId;
    _isLoadingMore = true;
    _safeNotify();

    try {
      final nextPage = await _apiService.fetchExercises(
        limit: 40,
        offset: _nextOffset,
        categoryId: requestCategoryId,
      );
      if (_isDisposed || _selectedCategoryId != requestCategoryId) return;

      final existingIds = _exercises.map((e) => e.id).toSet();
      final merged = List<Exercise>.from(_exercises);
      for (final item in nextPage.exercises) {
        if (existingIds.add(item.id)) {
          merged.add(_withFavoriteFlag(item));
        }
      }

      final combinedPage = ExercisePageResult(
        exercises: merged,
        totalCount: nextPage.totalCount,
        hasMore: nextPage.hasMore,
        nextOffset: nextPage.nextOffset,
      );
      _applyPageResult(combinedPage, categoryKey: requestCategoryId);
    } catch (error) {
      if (_isDisposed) return;
      _errorMessage = ApiException.fromError(error).message;
    } finally {
      _isLoadingMore = false;
      _safeNotify();
    }
  }

  /// Seçilen egzersiz için `GET /api/v2/exerciseinfo/{id}/` üzerinden tam detay verisini çeker.
  Future<Exercise?> loadExerciseDetail(
    Exercise baseExercise, {
    bool forceRefresh = false,
  }) async {
    final normalizedBase = _withFavoriteFlag(baseExercise);
    _selectedDetailExercise = normalizedBase;
    _detailErrorMessage = null;

    final int? apiId = baseExercise.apiId;
    if (apiId == null) {
      _isDetailLoading = false;
      _safeNotify();
      return normalizedBase;
    }

    if (!forceRefresh && _detailCache.containsKey(apiId)) {
      _selectedDetailExercise = _withFavoriteFlag(_detailCache[apiId]!);
      _isDetailLoading = false;
      _safeNotify();
      return _selectedDetailExercise;
    }

    _isDetailLoading = true;
    _safeNotify();

    try {
      final fresh = await _apiService.fetchExerciseDetail(apiId);
      if (_isDisposed) return null;

      final synced = _withFavoriteFlag(fresh);
      _detailCache[apiId] = synced;
      _selectedDetailExercise = synced;

      if (_favoritesById.containsKey(synced.id)) {
        _favoritesById[synced.id] = synced;
      }

      final listIdx = _exercises.indexWhere((e) => e.id == synced.id);
      if (listIdx != -1) {
        _exercises[listIdx] = synced;
      }

      return synced;
    } catch (error) {
      if (_isDisposed) return null;
      _detailErrorMessage = ApiException.fromError(error).message;
      return null;
    } finally {
      _isDetailLoading = false;
      _safeNotify();
    }
  }

  // --- Arama, Filtreleme, Sıralama ve Favoriler ---

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _safeNotify();
  }

  void setSortOption(ExerciseSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    _safeNotify();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    _safeNotify();
  }

  Future<void> clearFilters() async {
    _searchQuery = '';
    _onlyFavorites = false;
    _sortOption = ExerciseSortOption.defaultOrder;
    if (_selectedCategoryId != null) {
      await selectCategory(null);
    } else {
      _safeNotify();
    }
  }

  void toggleFavorite(String exerciseId, {Exercise? fallbackExercise}) {
    final bool currentlyFav = _favoritesById.containsKey(exerciseId);
    final bool nextFav = !currentlyFav;

    if (nextFav) {
      final source = getExerciseById(exerciseId) ?? fallbackExercise;
      if (source != null) {
        _favoritesById[exerciseId] = source.copyWith(isFavorite: true);
      }
    } else {
      _favoritesById.remove(exerciseId);
    }

    _exercises = _exercises
        .map((e) => e.id == exerciseId ? e.copyWith(isFavorite: nextFav) : e)
        .toList();

    for (final entry in _categoryCache.entries.toList()) {
      final updatedList = entry.value.exercises
          .map((e) => e.id == exerciseId ? e.copyWith(isFavorite: nextFav) : e)
          .toList();
      _categoryCache[entry.key] = ExercisePageResult(
        exercises: updatedList,
        totalCount: entry.value.totalCount,
        hasMore: entry.value.hasMore,
        nextOffset: entry.value.nextOffset,
      );
    }

    if (_selectedDetailExercise?.id == exerciseId) {
      _selectedDetailExercise =
          _selectedDetailExercise!.copyWith(isFavorite: nextFav);
    }

    final int? numericId = int.tryParse(exerciseId);
    if (numericId != null && _detailCache.containsKey(numericId)) {
      _detailCache[numericId] =
          _detailCache[numericId]!.copyWith(isFavorite: nextFav);
    }

    _safeNotify();
  }

  // --- Antrenman Kayıtları & İstatistik ---

  void addWorkoutLog(WorkoutLog log) {
    _workoutLogs.insert(0, log);
    _safeNotify();
  }

  void updateWorkoutLog(WorkoutLog updated) {
    final index = _workoutLogs.indexWhere((w) => w.id == updated.id);
    if (index == -1) return;
    _workoutLogs[index] = updated;
    _safeNotify();
  }

  void toggleWorkoutCompletion(String id) {
    final index = _workoutLogs.indexWhere((w) => w.id == id);
    if (index == -1) return;
    final current = _workoutLogs[index];
    _workoutLogs[index] = current.copyWith(isCompleted: !current.isCompleted);
    _safeNotify();
  }

  WorkoutLog? deleteWorkoutLog(String id) {
    final index = _workoutLogs.indexWhere((w) => w.id == id);
    if (index == -1) return null;
    final removed = _workoutLogs.removeAt(index);
    _safeNotify();
    return removed;
  }

  void restoreWorkoutLog(WorkoutLog log) {
    _workoutLogs.insert(0, log);
    _workoutLogs.sort((a, b) => b.date.compareTo(a.date));
    _safeNotify();
  }

  List<WorkoutLog> getWorkoutsInRange({required bool isMonthly}) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final cutoff = startOfToday.subtract(Duration(days: isMonthly ? 29 : 6));
    final list = _workoutLogs.where((w) => !w.date.isBefore(cutoff)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<WorkoutLog> getCompletedWorkoutsInRange({required bool isMonthly}) {
    return getWorkoutsInRange(isMonthly: isMonthly)
        .where((w) => w.isCompleted)
        .toList();
  }

  int get averageDailyWaterMl {
    if (_weeklyWaterMl.isEmpty) return 0;
    final sum = _weeklyWaterMl.values.fold<int>(0, (a, b) => a + b);
    return (sum / _weeklyWaterMl.length).round();
  }

  List<ChartBarEntry> getWeeklyChartData() {
    const weekdayLabels = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final List<ChartBarEntry> entries = [];

    for (int offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final completedForDay = _workoutLogs.where((w) {
        return w.isCompleted &&
            w.date.year == day.year &&
            w.date.month == day.month &&
            w.date.day == day.day;
      }).toList();

      final totalSets =
          completedForDay.fold<int>(0, (sum, item) => sum + item.sets);
      entries.add(
        ChartBarEntry(
          label: weekdayLabels[day.weekday - 1],
          count: completedForDay.length,
          totalSets: totalSets,
        ),
      );
    }
    return entries;
  }

  List<ChartBarEntry> getMonthlyChartData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final List<ChartBarEntry> entries = [];

    for (int weekIndex = 3; weekIndex >= 0; weekIndex--) {
      final endDay = today.subtract(Duration(days: weekIndex * 7));
      final startDay = endDay.subtract(const Duration(days: 6));

      final completedForWeek = _workoutLogs.where((w) {
        final logDay = DateTime(w.date.year, w.date.month, w.date.day);
        return w.isCompleted &&
            !logDay.isBefore(startDay) &&
            !logDay.isAfter(endDay);
      }).toList();

      final totalSets =
          completedForWeek.fold<int>(0, (sum, item) => sum + item.sets);
      entries.add(
        ChartBarEntry(
          label: '${4 - weekIndex}. Hf',
          count: completedForWeek.length,
          totalSets: totalSets,
        ),
      );
    }
    return entries;
  }

  Map<String, int> getMuscleGroupDistribution({required bool isMonthly}) {
    final completed = getCompletedWorkoutsInRange(isMonthly: isMonthly);
    final Map<String, int> counts = {};
    for (final log in completed) {
      counts[log.muscleGroup] = (counts[log.muscleGroup] ?? 0) + 1;
    }
    final sortedEntries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map<String, int>.fromEntries(sortedEntries);
  }

  // --- Yardımcı Dahili Metotlar ---

  void _applyPageResult(
    ExercisePageResult page, {
    required int? categoryKey,
  }) {
    final synced = page.exercises.map(_withFavoriteFlag).toList();
    _exercises = synced;
    _totalApiCount = page.totalCount;
    _hasMore = page.hasMore;
    _nextOffset = page.nextOffset;
    _categoryCache[categoryKey] = ExercisePageResult(
      exercises: synced,
      totalCount: page.totalCount,
      hasMore: page.hasMore,
      nextOffset: page.nextOffset,
    );
  }

  Exercise _withFavoriteFlag(Exercise exercise) {
    final fav = _favoritesById.containsKey(exercise.id);
    return exercise.isFavorite == fav
        ? exercise
        : exercise.copyWith(isFavorite: fav);
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }
}
