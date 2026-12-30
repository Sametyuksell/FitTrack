import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../models/workout_log.dart';
import '../providers/fitness_provider.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/network_exercise_image.dart';
import 'add_edit_workout_screen.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FitnessProvider>().loadExerciseDetail(widget.exercise);
    });
  }

  IconData _iconForMuscleGroup(String group) {
    switch (group) {
      case 'Göğüs':
        return Icons.fitness_center;
      case 'Sırt':
        return Icons.accessibility_new;
      case 'Bacak':
      case 'Baldır':
        return Icons.directions_run;
      case 'Omuz':
        return Icons.sports_gymnastics;
      case 'Kol':
        return Icons.sports_martial_arts;
      case 'Karın':
        return Icons.self_improvement;
      case 'Kardiyo':
        return Icons.favorite_outline;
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
    final Exercise current =
        (provider.selectedDetailExercise?.id == widget.exercise.id
                ? provider.selectedDetailExercise
                : provider.getExerciseById(widget.exercise.id)) ??
            widget.exercise;
    final bool isFavorite = provider.isExerciseFavorite(current.id);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name),
        actions: [
          if (current.apiId != null)
            IconButton(
              tooltip: 'Detayı API\'den yenile',
              onPressed: provider.isDetailLoading
                  ? null
                  : () => provider.loadExerciseDetail(
                        current,
                        forceRefresh: true,
                      ),
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () {
              provider.toggleFavorite(current.id, fallbackExercise: current);
              final added = !isFavorite;
              ScaffoldMessenger.of(context).clearSnackBars();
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
      body: Column(
        children: [
          if (provider.isDetailLoading)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _buildBody(context, provider, current, colorScheme),
          ),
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

  Widget _buildBody(
    BuildContext context,
    FitnessProvider provider,
    Exercise current,
    ColorScheme colorScheme,
  ) {
    if (provider.isDetailLoading && current.description.isEmpty) {
      return const LoadingWidget(
        message: 'Egzersiz detayları API üzerinden yükleniyor...',
      );
    }

    if (provider.detailErrorMessage != null && current.description.isEmpty) {
      return ErrorStateWidget(
        title: 'Detay Bilgisi Alınamadı',
        message: provider.detailErrorMessage!,
        onRetry: () => provider.loadExerciseDetail(
          widget.exercise,
          forceRefresh: true,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (provider.detailErrorMessage != null) ...[
          Card(
            color: colorScheme.errorContainer.withValues(alpha: 0.45),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: Icon(Icons.warning_amber_rounded,
                  color: colorScheme.error),
              title: Text(
                provider.detailErrorMessage!,
                style: const TextStyle(fontSize: 13),
              ),
              trailing: TextButton(
                onPressed: () => provider.loadExerciseDetail(
                  widget.exercise,
                  forceRefresh: true,
                ),
                child: const Text('Tekrar Dene'),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          height: 185,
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
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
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
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Ekipman: ${current.equipment} • Zorluk: ${current.difficulty}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (current.imageUrl != null &&
                        current.imageUrl!.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: NetworkExerciseImage(
                          imageUrl: current.imageUrl,
                          width: 108,
                          height: 108,
                          borderRadius: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (current.imageUrls.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: current.imageUrls.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: NetworkExerciseImage(
                    imageUrl: current.imageUrls[index],
                    width: 84,
                    height: 84,
                    borderRadius: 8,
                  ),
                );
              },
            ),
          ),
        ],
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
        if (current.primaryMuscles.isNotEmpty ||
            current.secondaryMuscles.isNotEmpty) ...[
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
                      Icon(Icons.accessibility_new,
                          color: colorScheme.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Çalıştırılan Kas Grupları',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (current.primaryMuscles.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Birincil Kaslar',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: current.primaryMuscles
                          .map(
                            (m) => Chip(
                              label: Text(m),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  if (current.secondaryMuscles.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'İkincil Kaslar',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: current.secondaryMuscles
                          .map(
                            (m) => Chip(
                              label: Text(m),
                              visualDensity: VisualDensity.compact,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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
        if (current.instructions.isNotEmpty) ...[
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
        ],
        if (current.apiId != null) ...[
          const SizedBox(height: 12),
          Text(
            'Kaynak: wger REST API (Kayıt #${current.apiId})'
            '${current.licenseAuthor != null ? ' • Yazar: ${current.licenseAuthor}' : ''}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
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
