import 'package:material_ui/material_ui.dart';

import '../providers/fitness_provider.dart';

/// Haftalık veya aylık tamamlanan antrenman sayısını sütun grafiği
/// olarak gösteren özel Material 3 bileşeni.
class WeeklyProgressChart extends StatefulWidget {
  final List<ChartBarEntry> entries;
  final String title;
  final String subtitle;

  const WeeklyProgressChart({
    super.key,
    required this.entries,
    required this.title,
    required this.subtitle,
  });

  @override
  State<WeeklyProgressChart> createState() => _WeeklyProgressChartState();
}

class _WeeklyProgressChartState extends State<WeeklyProgressChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant WeeklyProgressChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entries.length != widget.entries.length) {
      _selectedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const accentTeal = Color(0xFF2E7D6F);

    final int maxCount = widget.entries.fold<int>(
      0,
      (maxVal, e) => e.count > maxVal ? e.count : maxVal,
    );
    final int safeMax = maxCount > 0 ? maxCount : 1;

    final ChartBarEntry? selectedEntry =
        (_selectedIndex != null && _selectedIndex! < widget.entries.length)
            ? widget.entries[_selectedIndex!]
            : null;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart_rounded, color: colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 168,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(widget.entries.length, (index) {
                  final entry = widget.entries[index];
                  final bool isSelected = _selectedIndex == index;
                  final double ratio = entry.count / safeMax;
                  final double barHeight =
                      entry.count == 0 ? 8.0 : (ratio * 108.0).clamp(18.0, 108.0);

                  final Color barColor = entry.count == 0
                      ? colorScheme.surfaceContainerHighest
                      : (isSelected ? accentTeal : colorScheme.primary);

                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          _selectedIndex = isSelected ? null : index;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${entry.count}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: entry.count == 0
                                    ? colorScheme.onSurfaceVariant
                                    : (isSelected
                                        ? accentTeal
                                        : colorScheme.primary),
                              ),
                            ),
                            const SizedBox(height: 6),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              height: barHeight,
                              width: double.infinity,
                              constraints: const BoxConstraints(maxWidth: 32),
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                  bottom: Radius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? colorScheme.onSurface
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                selectedEntry != null
                    ? '${selectedEntry.label}: ${selectedEntry.count} tamamlanan antrenman • ${selectedEntry.totalSets} toplam set'
                    : 'Detay görmek için grafikteki bir sütuna dokunun.',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
