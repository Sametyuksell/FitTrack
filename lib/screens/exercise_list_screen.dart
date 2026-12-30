import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../providers/fitness_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/network_exercise_image.dart';
import 'exercise_detail_screen.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  late TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    final provider = context.read<FitnessProvider>();
    _searchController = TextEditingController(text: provider.searchQuery);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FitnessProvider>().loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      context.read<FitnessProvider>().setSearchQuery(value);
    });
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
        provider.selectedCategoryId != null ||
        provider.onlyFavorites ||
        provider.sortOption != ExerciseSortOption.defaultOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Egzersiz Kütüphanesi'),
        actions: [
          PopupMenuButton<ExerciseSortOption>(
            tooltip: 'Sırala',
            icon: const Icon(Icons.sort),
            initialValue: provider.sortOption,
            onSelected: provider.setSortOption,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ExerciseSortOption.defaultOrder,
                child: Text('Varsayılan Sıra'),
              ),
              PopupMenuItem(
                value: ExerciseSortOption.nameAsc,
                child: Text('İsme Göre (A → Z)'),
              ),
              PopupMenuItem(
                value: ExerciseSortOption.nameDesc,
                child: Text('İsme Göre (Z → A)'),
              ),
              PopupMenuItem(
                value: ExerciseSortOption.withImagesFirst,
                child: Text('Görselli Egzersizler Önce'),
              ),
            ],
          ),
          IconButton(
            tooltip: 'API verilerini yenile',
            onPressed: provider.isLoading
                ? null
                : () => provider.loadInitialData(forceRefresh: true),
            icon: const Icon(Icons.refresh),
          ),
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
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Egzersiz, kas grubu veya ekipman ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: (_searchController.text.isNotEmpty ||
                        provider.searchQuery.isNotEmpty)
                    ? IconButton(
                        tooltip: 'Aramayı temizle',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchDebounce?.cancel();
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
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Tümü'),
                      selected: provider.selectedCategoryId == null,
                      onSelected: (_) => provider.selectCategory(null),
                    ),
                  ),
                  ...provider.categories.map((category) {
                    final isSelected =
                        provider.selectedCategoryId == category.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category.displayName),
                        selected: isSelected,
                        onSelected: (_) => provider.selectCategory(category),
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
                    label: Text(
                      'Favoriler (${provider.favoriteExercises.length})',
                    ),
                    selected: provider.onlyFavorites,
                    onSelected: (_) => provider.toggleOnlyFavorites(),
                  ),
                ],
              ),
            ),
          ),
          if (provider.isLoading && exercises.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    provider.onlyFavorites
                        ? '${exercises.length} favori egzersiz'
                        : (provider.totalApiCount > 0 &&
                                provider.searchQuery.isEmpty)
                            ? '${exercises.length} / ${provider.totalApiCount} egzersiz (wger API)'
                            : '${exercises.length} egzersiz listeleniyor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (hasActiveFilter)
                  TextButton(
                    onPressed: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      provider.clearFilters();
                    },
                    child: const Text('Filtreleri Temizle'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _buildBodyContent(
              context: context,
              provider: provider,
              exercises: exercises,
              hasActiveFilter: hasActiveFilter,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent({
    required BuildContext context,
    required FitnessProvider provider,
    required List<Exercise> exercises,
    required bool hasActiveFilter,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    // 1. LOADING durumu
    if (provider.isLoading && exercises.isEmpty && !provider.onlyFavorites) {
      return const LoadingWidget(
        message: 'Egzersizler wger REST API üzerinden yükleniyor...',
      );
    }

    // 2. ERROR durumu (Tekrar Dene destekli)
    if (provider.errorMessage != null &&
        exercises.isEmpty &&
        !provider.onlyFavorites) {
      return ErrorStateWidget(
        title: 'Egzersizler Yüklenemedi',
        message: provider.errorMessage!,
        onRetry: () => provider.loadInitialData(forceRefresh: true),
      );
    }

    // 3. EMPTY durumu
    if (exercises.isEmpty) {
      if (provider.onlyFavorites && provider.favoriteExercises.isEmpty) {
        return EmptyStateWidget(
          icon: Icons.favorite_border,
          title: 'Henüz favori egzersizin yok',
          subtitle:
              'Beğendiğin egzersizlerin yanındaki kalp ikonuna dokunarak favorilerine ekleyebilirsin.',
          actionLabel: 'Tüm Egzersizleri Gör',
          onAction: () {
            _searchDebounce?.cancel();
            _searchController.clear();
            provider.clearFilters();
          },
        );
      }

      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'Egzersiz bulunamadı',
        subtitle: hasActiveFilter
            ? 'Arama veya filtre kriterlerine uygun egzersiz bulunamadı.'
            : 'API üzerinden gösterilecek egzersiz kaydı bulunmuyor.',
        actionLabel: hasActiveFilter ? 'Filtreleri Temizle' : 'Tekrar Yükle',
        onAction: () {
          if (hasActiveFilter) {
            _searchDebounce?.cancel();
            _searchController.clear();
            provider.clearFilters();
          } else {
            provider.loadInitialData(forceRefresh: true);
          }
        },
      );
    }

    // 4. SUCCESS durumu (dinamik ListView.builder + RefreshIndicator + sayfalama)
    final bool showLoadMore = provider.hasMore &&
        !provider.onlyFavorites &&
        provider.searchQuery.isEmpty;

    return RefreshIndicator(
      onRefresh: () => provider.loadInitialData(forceRefresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: exercises.length + (showLoadMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == exercises.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: provider.isLoadingMore
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : OutlinedButton.icon(
                        onPressed: provider.loadMoreExercises,
                        icon: const Icon(Icons.expand_more),
                        label: const Text('Daha Fazla Egzersiz Yükle'),
                      ),
              ),
            );
          }

          final exercise = exercises[index];
          final diffColor = _difficultyColor(exercise.difficulty);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              onTap: () => _openDetail(exercise),
              leading: NetworkExerciseImage(
                imageUrl: exercise.imageUrl,
                width: 56,
                height: 56,
                borderRadius: 12,
              ),
              title: Text(
                exercise.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                    onPressed: () => provider.toggleFavorite(
                      exercise.id,
                      fallbackExercise: exercise,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
