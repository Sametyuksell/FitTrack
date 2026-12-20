import 'package:flutter/foundation.dart';

import '../models/exercise.dart';
import '../models/workout_log.dart';
import '../services/mock_data_service.dart';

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

/// Uygulamanın egzersiz kütüphanesi, favoriler, antrenman kayıtları ve
/// istatistik verilerini merkezi olarak yöneten Provider sınıfı.
class FitnessProvider extends ChangeNotifier {
  final List<Exercise> _exercises;
  final List<WorkoutLog> _workoutLogs;
  final Map<String, int> _weeklyWaterMl;

  String _searchQuery = '';
  String _selectedMuscleGroup = 'Tümü';
  bool _onlyFavorites = false;

  FitnessProvider()
      : _exercises = List<Exercise>.from(MockDataService.getExercises()),
        _workoutLogs =
            List<WorkoutLog>.from(MockDataService.getInitialWorkoutLogs()),
        _weeklyWaterMl =
            Map<String, int>.from(MockDataService.getWeeklyWaterHistoryMl());

  List<Exercise> get exercises => List.unmodifiable(_exercises);
  List<WorkoutLog> get workoutLogs => List.unmodifiable(_workoutLogs);
  Map<String, int> get weeklyWaterMl => Map.unmodifiable(_weeklyWaterMl);

  List<WorkoutLog> get todayWorkouts {
    final now = DateTime.now();
    return _workoutLogs.where((w) {
      return w.date.year == now.year &&
          w.date.month == now.month &&
          w.date.day == now.day;
    }).toList();
  }

  String get searchQuery => _searchQuery;
  String get selectedMuscleGroup => _selectedMuscleGroup;
  bool get onlyFavorites => _onlyFavorites;

  List<Exercise> get favoriteExercises =>
      _exercises.where((e) => e.isFavorite).toList();

  List<Exercise> get filteredExercises {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    return _exercises.where((exercise) {
      final matchesMuscle = _selectedMuscleGroup == 'Tümü' ||
          exercise.muscleGroup == _selectedMuscleGroup;
      final matchesFavorite = !_onlyFavorites || exercise.isFavorite;
      final matchesQuery = normalizedQuery.isEmpty ||
          exercise.name.toLowerCase().contains(normalizedQuery) ||
          exercise.muscleGroup.toLowerCase().contains(normalizedQuery) ||
          exercise.equipment.toLowerCase().contains(normalizedQuery);
      return matchesMuscle && matchesFavorite && matchesQuery;
    }).toList();
  }

  Exercise? getExerciseById(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setMuscleGroup(String muscleGroup) {
    if (_selectedMuscleGroup == muscleGroup) return;
    _selectedMuscleGroup = muscleGroup;
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedMuscleGroup = 'Tümü';
    _onlyFavorites = false;
    notifyListeners();
  }

  void toggleFavorite(String exerciseId) {
    final index = _exercises.indexWhere((e) => e.id == exerciseId);
    if (index == -1) return;
    final current = _exercises[index];
    _exercises[index] = current.copyWith(isFavorite: !current.isFavorite);
    notifyListeners();
  }

  void addWorkoutLog(WorkoutLog log) {
    _workoutLogs.insert(0, log);
    notifyListeners();
  }

  void updateWorkoutLog(WorkoutLog updated) {
    final index = _workoutLogs.indexWhere((w) => w.id == updated.id);
    if (index == -1) return;
    _workoutLogs[index] = updated;
    notifyListeners();
  }

  void toggleWorkoutCompletion(String id) {
    final index = _workoutLogs.indexWhere((w) => w.id == id);
    if (index == -1) return;
    final current = _workoutLogs[index];
    _workoutLogs[index] = current.copyWith(isCompleted: !current.isCompleted);
    notifyListeners();
  }

  WorkoutLog? deleteWorkoutLog(String id) {
    final index = _workoutLogs.indexWhere((w) => w.id == id);
    if (index == -1) return null;
    final removed = _workoutLogs.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreWorkoutLog(WorkoutLog log) {
    _workoutLogs.insert(0, log);
    _workoutLogs.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  List<WorkoutLog> getWorkoutsInRange({required bool isMonthly}) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final cutoff =
        startOfToday.subtract(Duration(days: isMonthly ? 29 : 6));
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

  /// Son 7 gün için günlük tamamlanan antrenman sayıları.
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

  /// Son 4 hafta için haftalık tamamlanan antrenman sayıları.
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
}
