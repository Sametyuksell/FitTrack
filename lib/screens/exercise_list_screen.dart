import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../providers/fitness_provider.dart';
import '../services/mock_data_service.dart';
import 'exercise_detail_screen.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<FitnessProvider>().searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Başlangıç':
        return const Color(0xFF2E7D6F);
      case 'Orta':
        return const Color(0xFFD97706);
      case 'İleri':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF1B365D);
    }
  }

  void _openDetail(Exercise exercise) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(exercise: exercise),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FitnessProvider>();
    final exercises = provider.filteredExercises;
    final colorScheme = Theme.of(context).colorScheme;
    final hasActiveFilter = provider.searchQuery.isNotEmpty ||
        provider.selectedMuscleGroup != 'Tümü' ||
        provider.onlyFavorites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Egzersiz Kütüphanesi'),
        actions: [
          IconButton(
            tooltip: provider.onlyFavorites
                ? 'Tüm egzersizleri göster'
                : 'Sadece favorileri göster',
            onPressed: provider.toggleOnlyFavorites,
            icon: Icon(
              provider.onlyFavorites ? Icons.favorite : Icons.favorite_border,
              color: provider.onlyFavorites ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Egzersiz, kas grubu veya ekipman ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: provider.searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Aramayı temizle',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                isDense: true,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                ...MockDataService.muscleGroups.map((group) {
                  final isSelected = provider.selectedMuscleGroup == group;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(group),
                      selected: isSelected,
                      onSelected: (_) => provider.setMuscleGroup(group),
                    ),
                  );
                }),
                FilterChip(
                  avatar: Icon(
                    provider.onlyFavorites
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 16,
                    color: provider.onlyFavorites ? Colors.redAccent : null,
                  ),
                  label: Text('Favoriler (${provider.favoriteExercises.length})'),
                  selected: provider.onlyFavorites,
                  onSelected: (_) => provider.toggleOnlyFavorites(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${exercises.length} egzersiz listeleniyor',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (hasActiveFilter)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      provider.clearFilters();
                    },
                    child: const Text('Filtreleri Temizle'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: exercises.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Arama kriterlerine uygun egzersiz bulunamadı.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              _searchController.clear();
                              provider.clearFilters();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Tümünü Göster'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: exercises.length,
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      final diffColor = _difficultyColor(exercise.difficulty);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          onTap: () => _openDetail(exercise),
                          leading: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconForMuscleGroup(exercise.muscleGroup),
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            exercise.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${exercise.muscleGroup} • ${exercise.equipment}',
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: diffColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    exercise.difficulty,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: diffColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: exercise.isFavorite
                                    ? 'Favorilerden çıkar'
                                    : 'Favorilere ekle',
                                icon: Icon(
                                  exercise.isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: exercise.isFavorite
                                      ? Colors.redAccent
                                      : colorScheme.onSurfaceVariant,
                                ),
                                onPressed: () =>
                                    provider.toggleFavorite(exercise.id),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
