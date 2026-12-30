import 'package:material_ui/material_ui.dart';

class WorkoutCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isCompleted;
  final ValueChanged<bool?> onToggleComplete;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const WorkoutCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.onToggleComplete,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: isCompleted,
          onChanged: onToggleComplete,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onDelete != null)
              IconButton(
                tooltip: 'Antrenmanı sil',
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
