import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout_log.dart';
import '../providers/fitness_provider.dart';
import '../widgets/weekly_progress_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isMonthly = false;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String _formatVolume(double volume) {
    if (volume >= 1000) {
      return '${(volume / 1000).toStringAsFixed(1)} ton';
    }
    return '${volume.toStringAsFixed(0)} kg';
  }

  void _deleteWorkout(BuildContext context, WorkoutLog log) {
    final provider = context.read<FitnessProvider>();
    final removed = provider.deleteWorkoutLog(log.id);
    if (removed == null) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removed.title} kaydı silindi.'),
        action: SnackBarAction(
          label: 'Geri Al',
          onPressed: () => provider.restoreWorkoutLog(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FitnessProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    const accentTeal = Color(0xFF2E7D6F);

    final completedLogs =
        provider.getCompletedWorkoutsInRange(isMonthly: _isMonthly);
    final chartEntries = _isMonthly
        ? provider.getMonthlyChartData()
        : provider.getWeeklyChartData();
    final muscleDist =
        provider.getMuscleGroupDistribution(isMonthly: _isMonthly);

    final int totalSets =
        completedLogs.fold<int>(0, (sum, w) => sum + w.sets);
    final double totalVolume =
        completedLogs.fold<double>(0, (sum, w) => sum + w.totalVolume);
    final int avgWaterMl = provider.averageDailyWaterMl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler ve Geçmiş'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                label: Text('Haftalık'),
                icon: Icon(Icons.view_week_outlined),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text('Aylık'),
                icon: Icon(Icons.calendar_month_outlined),
              ),
            ],
            selected: {_isMonthly},
            onSelectionChanged: (selection) {
              setState(() => _isMonthly = selection.first);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryMetricCard(
                  icon: Icons.check_circle_outline,
                  color: accentTeal,
                  label: 'Tamamlanan',
                  value: '${completedLogs.length}',
                  unit: 'antrenman',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetricCard(
                  icon: Icons.repeat_rounded,
                  color: colorScheme.primary,
                  label: 'Toplam Set',
                  value: '$totalSets',
                  unit: 'set',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SummaryMetricCard(
                  icon: Icons.fitness_center,
                  color: const Color(0xFFD97706),
                  label: 'Toplam Hacim',
                  value: _formatVolume(totalVolume),
                  unit: _isMonthly ? 'son 30 gün' : 'son 7 gün',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetricCard(
                  icon: Icons.water_drop_outlined,
                  color: Colors.blueAccent,
                  label: 'Ort. Günlük Su',
                  value: '$avgWaterMl',
                  unit: 'ml / gün',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          WeeklyProgressChart(
            entries: chartEntries,
            title: _isMonthly
                ? 'Aylık Antrenman Grafiği'
                : 'Haftalık Antrenman Grafiği',
            subtitle: _isMonthly
                ? 'Son 4 haftada tamamlanan antrenman sayıları'
                : 'Son 7 günde tamamlanan antrenman sayıları',
          ),
          if (muscleDist.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.pie_chart_outline,
                            color: colorScheme.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Kas Grubu Dağılımı',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...muscleDist.entries.map((entry) {
                      final ratio = completedLogs.isEmpty
                          ? 0.0
                          : entry.value / completedLogs.length;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${entry.value} antrenman (%${(ratio * 100).round()})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(6),
                              color: accentTeal,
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tamamlanan Antrenman Geçmişi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '${completedLogs.length} kayıt',
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (completedLogs.isEmpty)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Bu dönem için tamamlanmış antrenman kaydı bulunmuyor.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            ...completedLogs.map((log) {
              final weightPart =
                  log.weight > 0 ? ' • ${log.weight} kg' : ' • Vücut ağırlığı';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: accentTeal.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.check_rounded,
                      color: accentTeal,
                    ),
                  ),
                  title: Text(
                    log.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text('${log.sets} set x ${log.reps} tekrar$weightPart'),
                      Text(
                        '${log.muscleGroup} • ${_formatDate(log.date)}'
                        '${log.notes.isNotEmpty ? ' • ${log.notes}' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Kaydı sil',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteWorkout(context, log),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String unit;

  const _SummaryMetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              unit,
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
