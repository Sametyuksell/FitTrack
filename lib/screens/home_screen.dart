import 'package:flutter/material.dart';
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

  final List<Map<String, dynamic>> _workouts = [
    {
      'title': 'Bench Press',
      'sets': 4,
      'reps': 10,
      'weight': 50.0,
      'notes': 'Isınma sonrası',
      'isCompleted': true,
    },
    {
      'title': 'Squat',
      'sets': 3,
      'reps': 12,
      'weight': 40.0,
      'notes': '',
      'isCompleted': false,
    },
    {
      'title': 'Push-up',
      'sets': 3,
      'reps': 15,
      'weight': 0.0,
      'notes': 'Vücut ağırlığı',
      'isCompleted': false,
    },
  ];

  void _addWater() => setState(() => _waterMl += 250);

  void _removeWater() => setState(() {
        if (_waterMl >= 250) _waterMl -= 250;
      });

  Future<void> _openAddWorkout() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditWorkoutScreen()),
    );
    if (result != null) {
      setState(() => _workouts.add(result));
    }
  }

  Future<void> _openEditWorkout(int index) async {
   final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddEditWorkoutScreen(existingWorkout: _workouts[index]),
      ),
    );
    if (result != null) {
      setState(() => _workouts[index] = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount =
        _workouts.where((w) => w['isCompleted'] == true).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTrack – Ana Ekran'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Bugünkü Özet ($completedCount/${_workouts.length} tamamlandı)',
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
          ...List.generate(_workouts.length, (index) {
            final item = _workouts[index];
            final weightText =
                (item['weight'] as double) > 0 ? ' • ${item['weight']} kg' : '';
            return WorkoutCard(
              title: item['title'] as String,
              subtitle:
                  '${item['sets']} set x ${item['reps']} tekrar$weightText',
              isCompleted: item['isCompleted'] as bool,
              onToggleComplete: (val) {
                setState(() => item['isCompleted'] = val ?? false);
              },
              onTap: () => _openEditWorkout(index),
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
