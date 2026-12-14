import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/storage/photo_picker.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/core/widgets/plant_photo.dart';
import 'package:plant_lover/features/ai/presentation/ai_analysis_sheet.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/care/presentation/care_task_detail_sheet.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';
import 'package:plant_lover/features/plants/presentation/storage_limit_dialog.dart';

/// Displays plant profile, general species guidance, active tasks, and completion history.
class PlantDetailScreen extends ConsumerWidget {
  const PlantDetailScreen({super.key, required this.plantId});

  final String plantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plantAsync = ref.watch(plantByIdProvider(plantId));
    final photosAsync = ref.watch(photosForPlantProvider(plantId));
    final tasksAsync = ref.watch(tasksForPlantProvider(plantId));
    final completionsAsync = ref.watch(completionsForPlantProvider(plantId));

    return plantAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Plant')),
        body: const AppLoadingView(label: 'Loading plant...'),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Plant')),
        body: AppErrorView(
          title: 'Could not load plant',
          message: error is AppError
              ? error.message
              : 'An error occurred reading this plant.',
          onRetry: () => ref.invalidate(plantByIdProvider(plantId)),
        ),
      ),
      data: (plant) {
        if (plant == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Plant')),
            body: AppEmptyView(
              icon: Icons.yard_outlined,
              title: 'Plant not found',
              message: 'This plant may have been deleted.',
              actionLabel: 'Back to plants',
              onAction: () => context.go('/plants'),
            ),
          );
        }

        final speciesAsync = plant.speciesId != null
            ? ref.watch(speciesByIdProvider(plant.speciesId!))
            : const AsyncValue<Species?>.data(null);

        return Scaffold(
          appBar: AppBar(
            title: Text(plant.displayName),
            actions: [
              IconButton(
                tooltip: 'Edit plant',
                onPressed: () => context.push('/plants/${plant.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete plant',
                onPressed: () => _deletePlant(context, ref, plant),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              _PlantHeaderCard(plant: plant, species: speciesAsync.value),
              const SizedBox(height: AppTokens.spaceMd),
              FilledButton.tonalIcon(
                onPressed: () => showAiPlantScanSheet(context, plant: plant),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Scan & diagnose with AI'),
              ),
              const SizedBox(height: AppTokens.spaceLg),
              _CareGuidanceSection(
                speciesAsync: speciesAsync,
                hasSpeciesId: plant.speciesId != null,
              ),
              const SizedBox(height: AppTokens.spaceLg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Care tasks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        context.push('/plants/${plant.id}/tasks/add'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add task'),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceSm),
              tasksAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppTokens.spaceLg),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => AppErrorView(
                  title: 'Could not load care tasks',
                  message: error is AppError
                      ? error.message
                      : 'Failed loading tasks.',
                  onRetry: () => ref.invalidate(tasksForPlantProvider(plantId)),
                ),
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return Card(
                      color: AppTokens.surfaceMuted,
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.spaceLg),
                        child: Text(
                          plant.speciesId == null
                              ? 'No care tasks yet. Add a custom task when you know what routine fits this plant.'
                              : 'No care tasks yet. Tap "Add task" to schedule watering or other care.',
                        ),
                      ),
                    );
                  }
                  final todayLocal = ref
                      .read(clockProvider)
                      .nowUtc()
                      .toLocalDateOnly();
                  return Column(
                    children: [
                      for (final task in tasks) ...[
                        _PlantTaskTile(
                          task: task,
                          todayLocal: todayLocal,
                          onTap: () => showCareTaskDetailSheet(
                            context,
                            task: task,
                            plant: plant,
                          ),
                          onComplete: () => _quickComplete(context, ref, task),
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: AppTokens.spaceLg),
              _PlantPhotoHistorySection(plant: plant, photosAsync: photosAsync),
              const SizedBox(height: AppTokens.spaceXl),
              Text(
                'Completion history',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTokens.spaceSm),
              _CompletionHistorySection(
                tasks: tasksAsync.value ?? const <CareTask>[],
                completionsAsync: completionsAsync,
                onRetry: () =>
                    ref.invalidate(completionsForPlantProvider(plantId)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _quickComplete(
    BuildContext context,
    WidgetRef ref,
    CareTask task,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final outcome = await ref
          .read(plantCareCoordinatorProvider)
          .completeTask(taskId: task.id);
      final nextDue = outcome.value.updatedTask.nextDueAt;
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            nextDue != null
                ? 'Done "${task.title}". Next due ${DateFormat.yMMMd().format(nextDue.toLocal())}.'
                : 'Done "${task.title}".',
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

  Future<void> _deletePlant(
    BuildContext context,
    WidgetRef ref,
    Plant plant,
  ) async {
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Delete ${plant.displayName}?',
      message: 'This removes the plant, its care tasks, completion history, and stored photo from this device.',
    );
    if (!confirmed || !context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final warning = await ref
          .read(plantCareCoordinatorProvider)
          .deletePlant(plant.id);
      if (!context.mounted) return;
      context.go('/plants');
      messenger?.showSnackBar(
        SnackBar(content: Text(warning ?? 'Deleted "${plant.displayName}".')),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not delete plant.',
          ),
        ),
      );
    }
  }
}

class _PlantHeaderCard extends StatelessWidget {
  const _PlantHeaderCard({required this.plant, required this.species});

  final Plant plant;
  final Species? species;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlantPhoto(
                  relativePath: plant.photoPath,
                  size: 88,
                  semanticLabel: '${plant.displayName} photo',
                ),
                const SizedBox(width: AppTokens.spaceLg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.displayName,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppTokens.spaceXs),
                      Text(
                        species?.commonName ?? 'Species unknown',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppTokens.forestPrimary,
                        ),
                      ),
                      if (species?.scientificName != null)
                        Text(
                          species!.scientificName!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: AppTokens.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              plant.location,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (plant.notes != null) ...[
              const SizedBox(height: AppTokens.spaceMd),
              const Divider(),
              const SizedBox(height: AppTokens.spaceSm),
              Text('Notes', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppTokens.spaceXs),
              Text(plant.notes!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _CareGuidanceSection extends StatelessWidget {
  const _CareGuidanceSection({
    required this.speciesAsync,
    required this.hasSpeciesId,
  });

  final AsyncValue<Species?> speciesAsync;
  final bool hasSpeciesId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!hasSpeciesId) {
      return Card(
        color: AppTokens.surfaceMuted,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          child: Text(
            'No species selected. Edit this plant anytime to pick a species from the bundled guide for general light and watering notes.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    return speciesAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(AppTokens.spaceLg),
          child: Text('Loading species care summary...'),
        ),
      ),
      error: (error, _) => Card(
        color: AppTokens.errorContainer.withValues(alpha: 0.4),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          child: Text(
            error is AppError
                ? error.message
                : 'Could not load bundled species care summary.',
          ),
        ),
      ),
      data: (species) {
        if (species == null) {
          return Card(
            color: AppTokens.surfaceMuted,
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceLg),
              child: Text(
                'Species reference unavailable in current catalogue.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          );
        }
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Care summary', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppTokens.spaceSm),
                _SummaryLine(label: 'Light', value: species.lightGuidance),
                const SizedBox(height: AppTokens.spaceSm),
                _SummaryLine(
                  label: 'Watering',
                  value: species.wateringGuidance,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                _SummaryLine(label: 'Feeding', value: species.feedingGuidance),
                const SizedBox(height: AppTokens.spaceMd),
                Container(
                  padding: const EdgeInsets.all(AppTokens.spaceSm),
                  decoration: BoxDecoration(
                    color: AppTokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  ),
                  child: Text(
                    'Species guidance is general only—not a guaranteed diagnosis. Verify your plant\'s soil moisture, pot drainage, and indoor light.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium,
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

class _PlantTaskTile extends StatelessWidget {
  const _PlantTaskTile({
    required this.task,
    required this.todayLocal,
    required this.onTap,
    required this.onComplete,
  });

  final CareTask task;
  final DateTime todayLocal;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueUtc = task.nextDueAt;
    final dueLocalDate = dueUtc?.toLocalDateOnly();
    final isOverdue = dueLocalDate != null && dueLocalDate.isBefore(todayLocal);
    final isToday = dueLocalDate != null && dueLocalDate == todayLocal;

    final String dueLabel;
    if (dueLocalDate == null) {
      dueLabel = 'Unscheduled';
    } else if (isOverdue) {
      dueLabel = 'Overdue • ${DateFormat.MMMd().format(dueLocalDate)}';
    } else if (isToday) {
      dueLabel = 'Due today';
    } else {
      dueLabel = 'Due ${DateFormat.MMMd().format(dueLocalDate)}';
    }

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spaceLg,
          vertical: AppTokens.spaceXs,
        ),
        onTap: onTap,
        title: Text(task.title, style: theme.textTheme.titleSmall),
        subtitle: Row(
          children: [
            if (isOverdue) ...[
              const Icon(
                Icons.warning_amber_rounded,
                size: 14,
                color: AppTokens.warningFg,
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                task.intervalDays != null
                    ? '$dueLabel • Every ${task.intervalDays}d'
                    : dueLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isOverdue ? AppTokens.warningFg : null,
                  fontWeight: isOverdue ? FontWeight.w600 : null,
                ),
              ),
            ),
          ],
        ),
        trailing: FilledButton.tonal(
          onPressed: onComplete,
          child: const Text('Done'),
        ),
      ),
    );
  }
}

class _CompletionHistorySection extends StatelessWidget {
  const _CompletionHistorySection({
    required this.tasks,
    required this.completionsAsync,
    required this.onRetry,
  });

  final List<CareTask> tasks;
  final AsyncValue<List<CareCompletion>> completionsAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tasksById = {for (final t in tasks) t.id: t};
    return completionsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppTokens.spaceLg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => AppErrorView(
        title: 'Could not load history',
        message: error is AppError ? error.message : 'Failed loading history.',
        onRetry: onRetry,
      ),
      data: (completions) {
        if (completions.isEmpty) {
          return Card(
            color: AppTokens.surfaceMuted,
            child: const Padding(
              padding: EdgeInsets.all(AppTokens.spaceLg),
              child: Text('No completed care recorded yet.'),
            ),
          );
        }
        return Card(
          child: Column(
            children: [
              for (var i = 0; i < completions.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.check_circle_outline,
                    color: AppTokens.forestPrimary,
                  ),
                  title: Text(
                    tasksById[completions[i].taskId]?.title ?? 'Care task',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.yMMMd().add_jm().format(
                          completions[i].completedAt.toLocal(),
                        ),
                      ),
                      if (completions[i].note != null)
                        Text(
                          completions[i].note!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PlantPhotoHistorySection extends ConsumerStatefulWidget {
  const _PlantPhotoHistorySection({
    required this.plant,
    required this.photosAsync,
  });

  final Plant plant;
  final AsyncValue<List<PlantPhotoEntry>> photosAsync;

  @override
  ConsumerState<_PlantPhotoHistorySection> createState() =>
      _PlantPhotoHistorySectionState();
}

class _PlantPhotoHistorySectionState
    extends ConsumerState<_PlantPhotoHistorySection> {
  String? _selectedLocation;
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Photos & progress',
                style: theme.textTheme.titleLarge,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: _isAdding ? null : _addPhotoDialog,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Add photo'),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceSm),
        widget.photosAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppTokens.spaceLg),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => AppErrorView(
            title: 'Could not load photo history',
            message: error is AppError
                ? error.message
                : 'Failed loading plant photo history.',
            onRetry: () =>
                ref.invalidate(photosForPlantProvider(widget.plant.id)),
          ),
          data: (photos) {
            if (photos.isEmpty) {
              return Card(
                color: AppTokens.surfaceMuted,
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  child: Text(
                    'No photo timeline entries yet for ${widget.plant.displayName} (${widget.plant.location}). Add photos over time to compare progress and AI analysis.',
                  ),
                ),
              );
            }

            final locations = <String>[];
            final seenLoc = <String>{};
            for (final entry in photos) {
              final key = entry.location.trim().toLowerCase();
              if (seenLoc.add(key)) {
                locations.add(entry.location);
              }
            }

            final effectiveFilter =
                (_selectedLocation != null &&
                    locations.any(
                      (l) =>
                          l.toLowerCase() == _selectedLocation!.toLowerCase(),
                    ))
                ? _selectedLocation
                : null;

            final filtered = effectiveFilter == null
                ? photos
                : photos
                      .where(
                        (p) =>
                            p.location.toLowerCase() ==
                            effectiveFilter.toLowerCase(),
                      )
                      .toList(growable: false);

            final comparison = buildPhotoProgressComparison(
              filtered,
              locationFilter: effectiveFilter,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (locations.length > 1) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All locations'),
                          selected: effectiveFilter == null,
                          onSelected: (_) =>
                              setState(() => _selectedLocation = null),
                        ),
                        const SizedBox(width: AppTokens.spaceSm),
                        for (final loc in locations) ...[
                          ChoiceChip(
                            label: Text(loc),
                            selected:
                                effectiveFilter?.toLowerCase() ==
                                loc.toLowerCase(),
                            onSelected: (_) =>
                                setState(() => _selectedLocation = loc),
                          ),
                          const SizedBox(width: AppTokens.spaceSm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                ],
                if (comparison != null) ...[
                  _ProgressComparisonCard(comparison: comparison),
                  const SizedBox(height: AppTokens.spaceMd),
                ],
                for (final entry in filtered) ...[
                  _PhotoHistoryCard(
                    entry: entry,
                    onAnalyze: () => showAiPlantScanSheet(
                      context,
                      plant: widget.plant,
                      existingEntry: entry,
                    ),
                    onArchive: entry.isArchived
                        ? null
                        : () => _archiveEntry(entry),
                    onDelete: () => _deleteEntry(entry),
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _addPhotoDialog() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final locationController = TextEditingController(
      text: widget.plant.location,
    );
    final source = await showDialog<PhotoSourceKind>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add plant photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: locationController,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Location for this photo',
                hintText: 'e.g. Living room window',
              ),
            ),
            const SizedBox(height: AppTokens.spaceSm),
            const Text('Choose where to get the photo:'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(dialogContext).pop(PhotoSourceKind.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Gallery'),
          ),
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(dialogContext).pop(PhotoSourceKind.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Camera'),
          ),
        ],
      ),
    );
    final targetLocation = locationController.text.trim().isEmpty
        ? widget.plant.location
        : locationController.text.trim();
    locationController.dispose();

    if (source == null || !mounted) return;

    try {
      final path = await ref.read(photoPickerProvider).pickImage(source);
      if (path == null || !mounted) return;
      await _savePickedPhoto(sourcePath: path, location: targetLocation);
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not add photo.',
          ),
        ),
      );
    }
  }

  Future<void> _savePickedPhoto({
    required String sourcePath,
    required String location,
  }) async {
    setState(() => _isAdding = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final outcome = await ref
          .read(plantCareCoordinatorProvider)
          .addPhotoToPlant(
            plantId: widget.plant.id,
            location: location,
            sourceFilePath: sourcePath,
          );
      if (!mounted) return;
      messenger?.showSnackBar(
        SnackBar(content: Text('Added photo at "$location".')),
      );
      for (final achievement in outcome.newlyUnlocked) {
        showAchievementUnlockedOnMessenger(
          messenger,
          title: achievement.title,
          description: achievement.description,
        );
      }
    } on StorageLimitExceededError catch (limitError) {
      if (!mounted) return;
      final resolved = await showStorageLimitDialog(
        context,
        ref,
        error: limitError,
      );
      if (resolved && mounted) {
        await _savePickedPhoto(sourcePath: sourcePath, location: location);
      }
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not save photo.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _archiveEntry(PlantPhotoEntry entry) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await ref.read(plantPhotoRepositoryProvider).archivePhoto(entry.id);
      messenger?.showSnackBar(
        const SnackBar(
          content: Text(
            'Moved photo to archive. Plant and AI notes remain preserved.',
          ),
        ),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not archive photo.',
          ),
        ),
      );
    }
  }

  Future<void> _deleteEntry(PlantPhotoEntry entry) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Delete photo?',
      message:
          'Remove this photo from ${entry.plantNameSnapshot} (${entry.location})?',
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(plantCareCoordinatorProvider).clearPhoto(entry.id);
      messenger?.showSnackBar(const SnackBar(content: Text('Photo deleted.')));
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not delete photo.',
          ),
        ),
      );
    }
  }
}

class _ProgressComparisonCard extends StatelessWidget {
  const _ProgressComparisonCard({required this.comparison});

  final PhotoProgressComparison comparison;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: AppTokens.sageContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.timeline_outlined,
                  color: AppTokens.forestPrimary,
                ),
                const SizedBox(width: AppTokens.spaceSm),
                Expanded(
                  child: Text(
                    'Progress (${comparison.timeframeLabel} • ${comparison.location})',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ComparisonColumn(
                    label:
                        'Earlier (${DateFormat.MMMd().format(comparison.earlier.capturedAt.toLocal())})',
                    entry: comparison.earlier,
                  ),
                ),
                const SizedBox(width: AppTokens.spaceMd),
                Expanded(
                  child: _ComparisonColumn(
                    label:
                        'Latest (${DateFormat.MMMd().format(comparison.latest.capturedAt.toLocal())})',
                    entry: comparison.latest,
                  ),
                ),
              ],
            ),
            if (comparison.resolvedIssues.isNotEmpty ||
                comparison.newIssues.isNotEmpty) ...[
              const SizedBox(height: AppTokens.spaceMd),
              Wrap(
                spacing: AppTokens.spaceXs,
                runSpacing: AppTokens.spaceXs,
                children: [
                  for (final resolved in comparison.resolvedIssues)
                    Chip(
                      backgroundColor: AppTokens.successBg,
                      label: Text('Resolved: $resolved'),
                      visualDensity: VisualDensity.compact,
                    ),
                  for (final added in comparison.newIssues)
                    Chip(
                      backgroundColor: AppTokens.warningBg,
                      label: Text('New: $added'),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ComparisonColumn extends StatelessWidget {
  const _ComparisonColumn({required this.label, required this.entry});

  final String label;
  final PlantPhotoEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: AppTokens.spaceXs),
        PlantPhoto(
          relativePath: entry.photoPath,
          size: 72,
          borderRadius: AppTokens.radiusSm,
        ),
        const SizedBox(height: AppTokens.spaceXs),
        Text(
          entry.aiHealthSummary ?? '',
          style: theme.textTheme.bodySmall,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _PhotoHistoryCard extends StatelessWidget {
  const _PhotoHistoryCard({
    required this.entry,
    required this.onAnalyze,
    required this.onArchive,
    required this.onDelete,
  });

  final PlantPhotoEntry entry;
  final VoidCallback onAnalyze;
  final VoidCallback? onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateText = DateFormat.yMMMd().add_jm().format(
      entry.capturedAt.toLocal(),
    );
    final sizeText = StorageUsageSummary.formatBytes(entry.sizeBytes);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlantPhoto(
                  relativePath: entry.photoPath,
                  size: 64,
                  borderRadius: AppTokens.radiusSm,
                ),
                const SizedBox(width: AppTokens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.plantNameSnapshot} • ${entry.location}',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.sizeBytes > 0
                            ? '$dateText • $sizeText'
                            : dateText,
                        style: theme.textTheme.bodySmall,
                      ),
                      if (entry.isArchived) ...[
                        const SizedBox(height: 4),
                        Chip(
                          label: const Text('Archived'),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppTokens.surfaceMuted,
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Photo actions',
                  onSelected: (value) {
                    if (value == 'analyze') onAnalyze();
                    if (value == 'archive' && onArchive != null) onArchive!();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'analyze',
                      child: ListTile(
                        leading: Icon(Icons.auto_awesome_outlined),
                        title: Text('Analyze with AI'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    if (onArchive != null)
                      const PopupMenuItem(
                        value: 'archive',
                        child: ListTile(
                          leading: Icon(Icons.archive_outlined),
                          title: Text('Archive photo'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Delete photo'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (entry.hasAnalysis) ...[
              const SizedBox(height: AppTokens.spaceSm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.spaceSm),
                decoration: BoxDecoration(
                  color: AppTokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI check (${entry.aiConfidence?.label ?? 'Low'} confidence)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppTokens.forestPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.aiHealthSummary!,
                      style: theme.textTheme.bodySmall,
                    ),
                    if (entry.aiPossibleIssues.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Issues: ${entry.aiPossibleIssues.join('; ')}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTokens.warningFg,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: AppTokens.spaceSm),
              TextButton.icon(
                onPressed: onAnalyze,
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: const Text('Run AI analysis on this photo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
