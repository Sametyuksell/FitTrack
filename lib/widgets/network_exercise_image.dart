import 'package:material_ui/material_ui.dart';

/// Uzak sunucudan (REST API) gelen egzersiz görsellerini yüklenme ve hata
/// durumlarını yöneterek güvenli şekilde görüntüleyen bileşen.
class NetworkExerciseImage extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final double borderRadius;

  const NetworkExerciseImage({
    super.key,
    required this.imageUrl,
    this.width = 56,
    this.height = 56,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cleanUrl = imageUrl?.trim();

    Widget buildFallback() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Icon(
          Icons.fitness_center,
          color: colorScheme.primary,
          size: width * 0.45,
        ),
      );
    }

    if (cleanUrl == null || cleanUrl.isEmpty) {
      return buildFallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        cleanUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => buildFallback(),
      ),
    );
  }
}
