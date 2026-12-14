import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/achievements/domain/achievement.dart';

/// Displays all five optional achievements with unlock state and progress.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementsAsync = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: achievementsAsync.when(
        loading: () => const AppLoadingView(label: 'Loading achievements...'),
        error: (error, _) => AppErrorView(
          title: 'Could not load achievements',
          message: error is AppError
              ? error.message
              : 'An error occurred reading achievements.',
          onRetry: () => ref.invalidate(achievementsProvider),
        ),
        data: (items) {
          final unlockedCount = items.where((a) => a.isUnlocked).length;
          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              Card(
                color: AppTokens.surfaceMuted,
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_outlined,
                        color: AppTokens.forestPrimary,
                        size: 28,
                      ),
                      const SizedBox(width: AppTokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$unlockedCount of ${items.length} unlocked',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Gentle milestones for building your plant-care routine.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceLg),
              for (final status in items) ...[
                _AchievementCard(status: status),
                const SizedBox(height: AppTokens.spaceMd),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.status});

  final AchievementStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final def = status.definition;
    final unlocked = status.isUnlocked;
    final dateText = unlocked
        ? DateFormat.yMMMd().format(status.unlockedAt!.toLocal())
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: unlocked
                    ? AppTokens.sageContainer
                    : AppTokens.surfaceMuted,
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              ),
              child: Icon(
                _iconForKey(def.iconKey),
                color: unlocked
                    ? AppTokens.forestPrimary
                    : AppTokens.textSecondary,
              ),
            ),
            const SizedBox(width: AppTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          def.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppTokens.spaceSm),
                      _StateChip(unlocked: unlocked),
                    ],
                  ),
                  const SizedBox(height: AppTokens.spaceXs),
                  Text(def.description, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppTokens.spaceSm),
                  if (unlocked && dateText != null)
                    Text(
                      'Unlocked on $dateText',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTokens.successFg,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else ...[
                    LinearProgressIndicator(
                      value: def.targetCount == 0
                          ? 0
                          : status.clampedProgress / def.targetCount,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    Text(
                      '${status.clampedProgress} / ${def.targetCount}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForKey(String key) {
    return switch (key) {
      'sprout' => Icons.eco_outlined,
      'collection' => Icons.yard_outlined,
      'water_drop' => Icons.water_drop_outlined,
      'sparkle' => Icons.auto_awesome_outlined,
      'photo' => Icons.photo_camera_outlined,
      _ => Icons.emoji_events_outlined,
    };
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.unlocked});

  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: unlocked ? AppTokens.successBg : AppTokens.surfaceMuted,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unlocked ? Icons.check_circle_outline : Icons.lock_outline,
            size: 14,
            color: unlocked ? AppTokens.successFg : AppTokens.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            unlocked ? 'Unlocked' : 'Locked',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: unlocked ? AppTokens.successFg : AppTokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
