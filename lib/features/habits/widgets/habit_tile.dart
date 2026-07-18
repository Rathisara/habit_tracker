import 'package:flutter/material.dart';

import '../models/habit_model.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.onComplete,
    required this.onArchive,
  });

  final HabitModel habit;
  final bool isCompleted;
  final VoidCallback onComplete;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final color = HabitModel.parseColor(habit.color);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          foregroundColor: color,
          child: Icon(HabitModel.iconFromName(habit.icon)),
        ),
        title: Text(habit.title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, decoration: isCompleted ? TextDecoration.lineThrough : null)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if ((habit.description ?? '').isNotEmpty)
                Text(habit.description!, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(habit.reminderTime ?? 'No reminder'),
                ],
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(value: isCompleted, onChanged: isCompleted ? null : (_) => onComplete()),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'archive') {
                  onArchive();
                }
              },
              itemBuilder: (context) => const [PopupMenuItem(value: 'archive', child: Text('Archive habit'))],
            ),
          ],
        ),
        onTap: isCompleted ? null : onComplete,
      ),
    );
  }
}