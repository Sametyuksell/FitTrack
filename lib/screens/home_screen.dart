import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/workout_log.dart';
import '../providers/fitness_provider.dart';
import '../widgets/water_tracker_card.dart';
import '../widgets/workout_card.dart';
import 'add_edit_workout_screen.dart';

class HomeScreen extends StatefulWidget {
  final int waterGoalMl;

  const HomeScreen({super.key, this.waterGoalMl = 2500});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _waterMl = 1000;

  void _addWater() => setState(() => _waterMl += 250);

  void _removeWater() => setState(() {
        if (_waterMl >= 250) _waterMl -= 250;
      });

  Future<void> _openAddWorkout() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditWorkoutScreen()),
    );
    if (result != null && mounted) {
      context
          .read<FitnessProvider>()
          .addWorkoutLog(WorkoutLog.fromFormMap(result));
    }
  }

  Future<void> _openEditWorkout(WorkoutLog existing) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddEditWorkoutScreen(existingWorkout: existing.toFormMap()),
      ),
    );
    if (result != null && mounted) {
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FitnessProvider>();
    final workouts = provider.todayWorkouts;
    final completedCount = workouts.where((w) => w.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTrack – Ana Ekran'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Bugünkü Özet ($completedCount/${workouts.length} tamamlandı)',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          WaterTrackerCard(
            currentMl: _waterMl,
            goalMl: widget.waterGoalMl,
            onAdd: _addWater,
            onRemove: _removeWater,
          ),
          const SizedBox(height: 20),
          const Text(
            'Bugünün Antrenmanı',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...workouts.map((item) {
            final weightText =
                item.weight > 0 ? ' • ${item.weight} kg' : '';
            return WorkoutCard(
              title: item.title,
              subtitle: '${item.sets} set x ${item.reps} tekrar$weightText',
              isCompleted: item.isCompleted,
              onToggleComplete: (_) {
                provider.toggleWorkoutCompletion(item.id);
              },
              onTap: () => _openEditWorkout(item),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddWorkout,
        icon: const Icon(Icons.add),
        label: const Text('Antrenman Ekle'),
      ),
    );
  }
}
