import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';

/// Opens a bottom sheet showing task guidance, completion note input, and edit/delete actions.
Future<void> showCareTaskDetailSheet(
  BuildContext context, {
  required CareTask task,
  required Plant plant,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => CareTaskDetailSheet(task: task, plant: plant),
  );
}

class CareTaskDetailSheet extends ConsumerStatefulWidget {
  const CareTaskDetailSheet({
    super.key,
    required this.task,
    required this.plant,
  });

  final CareTask task;
  final Plant plant;

  @override
  ConsumerState<CareTaskDetailSheet> createState() =>
      _CareTaskDetailSheetState();
}

class _CareTaskDetailSheetState extends ConsumerState<CareTaskDetailSheet> {
  final TextEditingController _noteController = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final task = widget.task;
    final dueLabel = task.nextDueAt == null
        ? 'Unscheduled'
        : DateFormat.yMMMEd().format(task.nextDueAt!.toLocal());

    return Padding(
      padding: EdgeInsets.only(
        left: AppTokens.spaceLg,
        right: AppTokens.spaceLg,
        top: AppTokens.spaceLg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppTokens.spaceLg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Chip(label: Text(task.taskType.label)),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit task',
                  onPressed: _isBusy
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          context.push(
                            '/plants/${widget.plant.id}/tasks/${task.id}/edit',
                          );
                        },
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete task',
                  onPressed: _isBusy ? null : _confirmDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(task.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppTokens.spaceXs),
            Text(
              '${widget.plant.displayName} • Due $dueLabel',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTokens.textSecondary,
              ),
            ),
            if (task.intervalDays != null) ...[
              const SizedBox(height: AppTokens.spaceXs),
              Text(
                'Repeats every ${task.intervalDays} ${task.intervalDays == 1 ? 'day' : 'days'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (task.instructions != null) ...[
              const SizedBox(height: AppTokens.spaceLg),
              Container(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                decoration: BoxDecoration(
                  color: AppTokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Care guidance', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppTokens.spaceXs),
                    Text(task.instructions!),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppTokens.spaceLg),
            TextField(
              controller: _noteController,
              maxLength: 500,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Completion note (optional)',
                hintText: 'e.g. Soil felt dry 3 cm down; watered well.',
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            FilledButton.icon(
              onPressed: _isBusy ? null : _markComplete,
              icon: _isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: const Text('Mark care done'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markComplete() async {
    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final outcome = await ref
          .read(plantCareCoordinatorProvider)
          .completeTask(taskId: widget.task.id, note: _noteController.text);
      if (!mounted) return;
      Navigator.of(context).pop();

      final nextDue = outcome.value.updatedTask.nextDueAt;
      final confirmText = nextDue != null
          ? 'Completed "${widget.task.title}". Next due ${DateFormat.yMMMd().format(nextDue.toLocal())}.'
          : 'Completed "${widget.task.title}".';
      messenger?.showSnackBar(SnackBar(content: Text(confirmText)));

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
      if (!mounted) return;
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not complete task.',
          ),
        ),
      );
      setState(() => _isBusy = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Delete care task?',
      message:
          'Delete "${widget.task.title}" and its completion history? This cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final warning = await ref
          .read(plantCareCoordinatorProvider)
          .deleteTask(widget.task.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger?.showSnackBar(
        SnackBar(content: Text(warning ?? 'Care task deleted.')),
      );
    } catch (error) {
      if (!mounted) return;
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not delete task.',
          ),
        ),
      );
      setState(() => _isBusy = false);
    }
  }
}
