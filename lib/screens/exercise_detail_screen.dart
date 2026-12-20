import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../models/workout_log.dart';
import '../providers/fitness_provider.dart';
import 'add_edit_workout_screen.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  IconData _iconForMuscleGroup(String group) {
    switch (group) {
      case 'Göğüs':
        return Icons.fitness_center;
      case 'Sırt':
        return Icons.accessibility_new;
      case 'Bacak':
        return Icons.directions_run;
      case 'Omuz':
        return Icons.sports_gymnastics;
      case 'Kol':
        return Icons.sports_martial_arts;
      case 'Karın':
        return Icons.self_improvement;
      default:
        return Icons.sports;
    }
  }

  Future<void> _addToProgram(BuildContext context, Exercise current) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditWorkoutScreen(
          initialTitle: current.name,
          initialSets: current.defaultSets,
          initialReps: current.defaultReps,
        ),
      ),
    );

    if (result != null && context.mounted) {
      final newLog = WorkoutLog.fromFormMap(
        result,
        muscleGroup: current.muscleGroup,
      );
      context.read<FitnessProvider>().addWorkoutLog(newLog);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${newLog.title} antrenman programına eklendi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FitnessProvider>();
    final current = provider.getExerciseById(exercise.id) ?? exercise;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name),
        actions: [
          IconButton(
            tooltip: current.isFavorite
                ? 'Favorilerden çıkar'
                : 'Favorilere ekle',
            icon: Icon(
              current.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: current.isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () {
              provider.toggleFavorite(current.id);
              final added = !current.isFavorite;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 2),
                  content: Text(
                    added
                        ? '${current.name} favorilere eklendi.'
                        : '${current.name} favorilerden çıkarıldı.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1B365D), Color(0xFF2E7D6F)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -12,
                  bottom: -12,
                  child: Icon(
                    _iconForMuscleGroup(current.muscleGroup),
                    size: 130,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          current.muscleGroup,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            current.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ekipman: ${current.equipment} • Zorluk: ${current.difficulty}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _InfoBadgeCard(
                  icon: Icons.track_changes,
                  label: 'Hedef Kas',
                  value: current.muscleGroup,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoBadgeCard(
                  icon: Icons.handyman_outlined,
                  label: 'Ekipman',
                  value: current.equipment,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoBadgeCard(
                  icon: Icons.repeat,
                  label: 'Önerilen',
                  value: '${current.defaultSets}x${current.defaultReps}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Egzersiz Özeti',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.description,
                    style: const TextStyle(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_list_numbered,
                          color: colorScheme.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Nasıl Yapılır?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(current.instructions.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: colorScheme.primaryContainer,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              current.instructions[index],
                              style: const TextStyle(height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: () => _addToProgram(context, current),
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Antrenman Programıma Ekle'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}

class _InfoBadgeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoBadgeCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Icon(icon, size: 20, color: colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
