import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../widgets/empty_habits_widget.dart';
import '../widgets/habit_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _confirmDeleteHabit(BuildContext context, HabitModel habit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Habit?'),
          content: const Text('Are you sure you want to delete this habit?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && context.mounted) {
      await context.read<HabitProvider>().deleteHabit(habit.id);
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final habits = habitProvider.activeHabits;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goNamed(AppRoutes.addHabitName),
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
      body: RefreshIndicator(
        onRefresh: habitProvider.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '${_greeting()}, ${authProvider.currentUser?.name ?? authProvider.currentUser?.email ?? 'there'}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text('Keep momentum with a clear plan for today.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _SummaryCard(label: 'Today', value: '${habitProvider.completedTodayCount}/${habitProvider.totalHabits}', icon: Icons.today_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _SummaryCard(label: 'Streak', value: '${habitProvider.currentStreak} day${habitProvider.currentStreak == 1 ? '' : 's'}', icon: Icons.local_fire_department_rounded)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today\'s Habits', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                TextButton(onPressed: habitProvider.isLoading ? null : habitProvider.refresh, child: const Text('Refresh')),
              ],
            ),
            const SizedBox(height: 8),
            if (habitProvider.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: LoadingWidget(message: 'Loading habits...'),
              )
            else if (habits.isEmpty)
              EmptyHabitsWidget(onAddHabit: () => context.goNamed(AppRoutes.addHabitName))
            else
              ...habits.map((habit) {
                final isCompleted = habitProvider.isHabitCompletedToday(habit.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HabitTile(
                    habit: habit,
                    isCompleted: isCompleted,
                    onComplete: () => context.read<HabitProvider>().markHabitCompleted(habit.id),
                    onEdit: () => context.pushNamed(AppRoutes.addHabitName, extra: habit),
                    onDelete: () => _confirmDeleteHabit(context, habit),
                  ),
                );
              }),
            if (habitProvider.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(habitProvider.errorMessage!, style: TextStyle(color: colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}