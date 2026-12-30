import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout_log.dart';
import '../providers/app_preferences_provider.dart';
import '../providers/fitness_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/network_exercise_image.dart';
import '../widgets/water_tracker_card.dart';
import '../widgets/workout_card.dart';
import 'add_edit_workout_screen.dart';
import 'exercise_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openAddWorkout(BuildContext context) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditWorkoutScreen()),
    );
    if (result != null && context.mounted) {
      context
          .read<FitnessProvider>()
          .addWorkoutLog(WorkoutLog.fromFormMap(result));
    }
  }

  Future<void> _openEditWorkout(
    BuildContext context,
    WorkoutLog existing,
  ) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddEditWorkoutScreen(existingWorkout: existing.toFormMap()),
      ),
    );
    if (result != null && context.mounted) {
      context.read<FitnessProvider>().updateWorkoutLog(
            WorkoutLog.fromFormMap(
              result,
              id: existing.id,
              muscleGroup: existing.muscleGroup,
              date: existing.date,
            ),
          );
    }
  }

  void _deleteWorkout(BuildContext context, WorkoutLog item) {
    final provider = context.read<FitnessProvider>();
    final removed = provider.deleteWorkoutLog(item.id);
    if (removed == null) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        showCloseIcon: true,
        content: Text('${removed.title} silindi.'),
        action: SnackBarAction(
          label: 'Geri Al',
          onPressed: () => provider.restoreWorkoutLog(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fitnessProvider = context.watch<FitnessProvider>();
    final prefsProvider = context.watch<AppPreferencesProvider>();
    final workouts = fitnessProvider.todayWorkouts;
    final favorites = fitnessProvider.favoriteExercises;
    final completedCount = workouts.where((w) => w.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTrack – Ana Ekran'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Text(
            'Bugünkü Özet ($completedCount/${workouts.length} tamamlandı)',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          WaterTrackerCard(
            currentMl: prefsProvider.dailyWaterMl,
            goalMl: prefsProvider.waterGoalMl,
            onAdd: () => context.read<AppPreferencesProvider>().addWater(),
            onRemove: () =>
                context.read<AppPreferencesProvider>().removeWater(),
          ),
          if (favorites.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Favori Egzersizlerim',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${favorites.length} kayıt',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 86,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favorites.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final exercise = favorites[index];
                  return SizedBox(
                    width: 220,
                    child: Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ExerciseDetailScreen(exercise: exercise),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              NetworkExerciseImage(
                                imageUrl: exercise.imageUrl,
                                width: 52,
                                height: 52,
                                borderRadius: 10,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      exercise.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${exercise.muscleGroup} • ${exercise.equipment}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Bugünün Antrenmanı',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (workouts.isEmpty)
            EmptyStateWidget(
              icon: Icons.fitness_center_outlined,
              title: 'Bugün için kayıtlı antrenman yok',
              subtitle:
                  'Yeni bir antrenman ekleyerek günlük hedefine başlayabilirsin.',
              actionLabel: 'Antrenman Ekle',
              onAction: () => _openAddWorkout(context),
            )
          else
            ...workouts.map((item) {
              final weightText =
                  item.weight > 0 ? ' • ${item.weight} kg' : '';
              return WorkoutCard(
                title: item.title,
                subtitle: '${item.sets} set x ${item.reps} tekrar$weightText',
                isCompleted: item.isCompleted,
                onToggleComplete: (_) {
                  context
                      .read<FitnessProvider>()
                      .toggleWorkoutCompletion(item.id);
                },
                onTap: () => _openEditWorkout(context, item),
                onDelete: () => _deleteWorkout(context, item),
              );
            }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddWorkout(context),
        icon: const Icon(Icons.add),
        label: const Text('Antrenman Ekle'),
      ),
    );
  }
}
