import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/core/widgets/plant_photo.dart';
import 'package:plant_lover/features/care/presentation/care_task_detail_sheet.dart';
import 'package:plant_lover/features/dashboard/domain/dashboard_grouping.dart';

/// Today dashboard showing overdue, due today, upcoming tasks, and plant summary.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final nowLocal = ref.read(clockProvider).nowUtc().toLocal();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            PlantLoverLogo(size: 28, borderRadius: 7),
            SizedBox(width: AppTokens.spaceSm),
            Flexible(
              child: Text('PlantLover', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Add plant',
            onPressed: () => context.push('/plants/add'),
            icon: const Icon(Icons.add),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: summaryAsync.when(
        loading: () => const AppLoadingView(label: 'Checking today\'s care...'),
        error: (error, _) => AppErrorView(
          title: 'Could not load dashboard',
          message: error is AppError
              ? error.message
              : 'An error occurred loading today\'s care tasks.',
          onRetry: () {
            ref.invalidate(allPlantsProvider);
            ref.invalidate(allCareTasksProvider);
          },
        ),
        data: (summary) {
          if (summary.totalPlants == 0) {
            return AppEmptyView(
              icon: Icons.local_florist_outlined,
              header: const PlantLoverLogo(size: 72, borderRadius: 18),
              title: 'Welcome to PlantLover',
              message: 'Built for plant lovers to manage their plants, add plant maintenance tasks, and schedule ongoing watering, feeding, and care.',
              actionLabel: 'Add plant',
              onAction: () => context.push('/plants/add'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              _HeaderCard(
                nowLocal: nowLocal,
                summary: summary,
                onAddPlant: () => context.push('/plants/add'),
              ),
              const SizedBox(height: AppTokens.spaceLg),
              if (!summary.hasAnyTasks)
                Card(
                  color: AppTokens.surfaceMuted,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceXl),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 36,
                          color: AppTokens.forestPrimary,
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        Text(
                          'Nothing scheduled right now',
                          style: theme.textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTokens.spaceXs),
                        Text(
                          'All caught up, or your plants only have unscheduled notes. Open a plant anytime to add a care task.',
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        OutlinedButton(
                          onPressed: () => context.go('/plants'),
                          child: const Text('View plants'),
                        ),
                      ],
                    ),
                  ),
                ),
              if (summary.overdue.isNotEmpty) ...[
                _SectionHeader(
                  icon: Icons.warning_amber_rounded,
                  title: 'Overdue care',
                  count: summary.overdue.length,
                  accentColor: AppTokens.warningFg,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                for (final item in summary.overdue) ...[
                  _DashboardTaskCard(
                    item: item,
                    dueLabel:
                        'Overdue • ${DateFormat.MMMd().format(item.localDueDate)}',
                    isOverdue: true,
                    onTap: () => showCareTaskDetailSheet(
                      context,
                      task: item.task,
                      plant: item.plant,
                    ),
                    onComplete: () => _completeTask(context, ref, item),
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                ],
                const SizedBox(height: AppTokens.spaceMd),
              ],
              if (summary.dueToday.isNotEmpty) ...[
                _SectionHeader(
                  icon: Icons.today_outlined,
                  title: 'Due today',
                  count: summary.dueToday.length,
                  accentColor: AppTokens.forestPrimary,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                for (final item in summary.dueToday) ...[
                  _DashboardTaskCard(
                    item: item,
                    dueLabel: 'Due today',
                    isOverdue: false,
                    onTap: () => showCareTaskDetailSheet(
                      context,
                      task: item.task,
                      plant: item.plant,
                    ),
                    onComplete: () => _completeTask(context, ref, item),
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                ],
                const SizedBox(height: AppTokens.spaceMd),
              ],
              if (summary.upcomingGroups.isNotEmpty) ...[
                _SectionHeader(
                  icon: Icons.event_note_outlined,
                  title: 'Upcoming',
                  count: summary.upcomingGroups.fold<int>(
                    0,
                    (sum, g) => sum + g.items.length,
                  ),
                  accentColor: AppTokens.textSecondary,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                for (final group in summary.upcomingGroups) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppTokens.spaceXs,
                      bottom: AppTokens.spaceXs,
                    ),
                    child: Text(
                      DateFormat.yMMMEd().format(group.localDate),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppTokens.textSecondary,
                      ),
                    ),
                  ),
                  for (final item in group.items) ...[
                    _DashboardTaskCard(
                      item: item,
                      dueLabel: DateFormat.MMMd().format(item.localDueDate),
                      isOverdue: false,
                      onTap: () => showCareTaskDetailSheet(
                        context,
                        task: item.task,
                        plant: item.plant,
                      ),
                      onComplete: () => _completeTask(context, ref, item),
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                  ],
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _completeTask(
    BuildContext context,
    WidgetRef ref,
    DashboardTaskItem item,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final outcome = await ref
          .read(plantCareCoordinatorProvider)
          .completeTask(taskId: item.task.id);
      final nextDue = outcome.value.updatedTask.nextDueAt;
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            nextDue != null
                ? 'Done "${item.task.title}" for ${item.plant.displayName}. Next due ${DateFormat.yMMMd().format(nextDue.toLocal())}.'
                : 'Done "${item.task.title}" for ${item.plant.displayName}.',
          ),
        ),
      );
      for (final achievement in outcome.newlyUnlocked) {
        showAchievementUnlockedOnMessenger(
          messenger,
          title: achievement.title,
          description: achievement.description,
        );
      }
      if (outcome.warningMessage != null) {
        messenger?.showSnackBar(
          SnackBar(content: Text(outcome.warningMessage!)),
        );
      }
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not complete care task.',
          ),
        ),
      );
    }
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.nowLocal,
    required this.summary,
    required this.onAddPlant,
  });

  final DateTime nowLocal;
  final DashboardSummary summary;
  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final greeting = switch (nowLocal.hour) {
      < 12 => 'Good morning',
      < 17 => 'Good afternoon',
      _ => 'Good evening',
    };

    return Card(
      color: AppTokens.sageContainer.withValues(alpha: 0.65),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting, style: theme.textTheme.headlineSmall),
                      Text(
                        DateFormat.yMMMMEEEEd().format(nowLocal),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: onAddPlant,
                  icon: const Icon(Icons.add),
                  label: const Text('Add plant'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Wrap(
              spacing: AppTokens.spaceSm,
              runSpacing: AppTokens.spaceSm,
              children: [
                _SummaryChip(
                  icon: Icons.yard_outlined,
                  label:
                      '${summary.totalPlants} ${summary.totalPlants == 1 ? 'plant' : 'plants'}',
                ),
                _SummaryChip(
                  icon: Icons.today_outlined,
                  label: '${summary.dueToday.length} due today',
                ),
                if (summary.overdue.isNotEmpty)
                  _SummaryChip(
                    icon: Icons.warning_amber_rounded,
                    label: '${summary.overdue.length} overdue',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTokens.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTokens.forestPrimary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTokens.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final int count;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: accentColor),
        const SizedBox(width: AppTokens.spaceSm),
        Text(
          '$title ($count)',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: accentColor),
        ),
      ],
    );
  }
}

class _DashboardTaskCard extends StatelessWidget {
  const _DashboardTaskCard({
    required this.item,
    required this.dueLabel,
    required this.isOverdue,
    required this.onTap,
    required this.onComplete,
  });

  final DashboardTaskItem item;
  final String dueLabel;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          child: Row(
            children: [
              PlantPhoto(
                relativePath: item.plant.photoPath,
                size: 48,
                borderRadius: AppTokens.radiusSm,
                semanticLabel: '${item.plant.displayName} photo',
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.task.title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.plant.displayName,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (isOverdue) ...[
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: AppTokens.warningFg,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          dueLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isOverdue
                                ? AppTokens.warningFg
                                : AppTokens.textSecondary,
                            fontWeight: isOverdue
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.spaceSm),
              Semantics(
                button: true,
                label:
                    'Complete ${item.task.title} for ${item.plant.displayName}',
                child: FilledButton.tonal(
                  onPressed: onComplete,
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
