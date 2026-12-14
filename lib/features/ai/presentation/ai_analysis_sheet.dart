import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/storage/photo_picker.dart';
import 'package:plant_lover/features/ai/data/http_plant_ai_analyzer.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';
import 'package:plant_lover/features/plants/presentation/storage_limit_dialog.dart';

/// Displays structured AI identification and health diagnosis results.
class AiAnalysisCard extends StatelessWidget {
  const AiAnalysisCard({
    super.key,
    required this.analysis,
    this.matchedSpeciesName,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final AiPlantAnalysis analysis;
  final String? matchedSpeciesName;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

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
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  color: AppTokens.forestPrimary,
                ),
                const SizedBox(width: AppTokens.spaceSm),
                Expanded(
                  child: Text(
                    analysis.identifiedName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text('${analysis.confidence.label} confidence'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (analysis.scientificName != null) ...[
              const SizedBox(height: 2),
              Text(
                analysis.scientificName!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (matchedSpeciesName != null) ...[
              const SizedBox(height: AppTokens.spaceSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceMd,
                  vertical: AppTokens.spaceXs,
                ),
                decoration: BoxDecoration(
                  color: AppTokens.sageContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                ),
                child: Text(
                  'Matched guide: $matchedSpeciesName',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTokens.forestOnContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppTokens.spaceMd),
            Text('Health assessment', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.spaceXs),
            Text(analysis.healthSummary, style: theme.textTheme.bodyMedium),
            if (analysis.possibleIssues.isNotEmpty) ...[
              const SizedBox(height: AppTokens.spaceMd),
              Text('Observed signs', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppTokens.spaceXs),
              for (final issue in analysis.possibleIssues)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppTokens.warningFg,
                      ),
                      const SizedBox(width: AppTokens.spaceSm),
                      Expanded(child: Text(issue)),
                    ],
                  ),
                ),
            ],
            if (analysis.lightGuidance != null) ...[
              const SizedBox(height: AppTokens.spaceMd),
              _DetailLine(label: 'Light', text: analysis.lightGuidance!),
            ],
            if (analysis.wateringGuidance != null) ...[
              const SizedBox(height: AppTokens.spaceSm),
              _DetailLine(label: 'Watering', text: analysis.wateringGuidance!),
            ],
            if (analysis.careSuggestions.isNotEmpty) ...[
              const SizedBox(height: AppTokens.spaceMd),
              Text('Suggested next steps', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppTokens.spaceXs),
              for (final step in analysis.careSuggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Expanded(child: Text(step)),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: AppTokens.spaceMd),
            Container(
              padding: const EdgeInsets.all(AppTokens.spaceSm),
              decoration: BoxDecoration(
                color: AppTokens.surfaceMuted,
                borderRadius: BorderRadius.circular(AppTokens.radiusSm),
              ),
              child: Text(
                'AI analysis from ${analysis.modelUsed}. Guidance is based only on the photo and is not a guaranteed diagnosis.',
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (primaryActionLabel != null || secondaryActionLabel != null) ...[
              const SizedBox(height: AppTokens.spaceMd),
              Wrap(
                spacing: AppTokens.spaceSm,
                runSpacing: AppTokens.spaceSm,
                children: [
                  if (primaryActionLabel != null && onPrimaryAction != null)
                    FilledButton.icon(
                      onPressed: onPrimaryAction,
                      icon: const Icon(Icons.check),
                      label: Text(primaryActionLabel!),
                    ),
                  if (secondaryActionLabel != null && onSecondaryAction != null)
                    OutlinedButton(
                      onPressed: onSecondaryAction,
                      child: Text(secondaryActionLabel!),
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

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.text});

  final String label;
  final String text;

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
          TextSpan(text: text),
        ],
      ),
    );
  }
}

/// Opens a modal sheet to scan an existing plant photo or a fresh photo
/// using the user's configured AI provider, tracking progress by location.
Future<void> showAiPlantScanSheet(
  BuildContext context, {
  required Plant plant,
  PlantPhotoEntry? existingEntry,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) =>
        AiPlantScanSheet(plant: plant, existingEntry: existingEntry),
  );
}

class AiPlantScanSheet extends ConsumerStatefulWidget {
  const AiPlantScanSheet({super.key, required this.plant, this.existingEntry});

  final Plant plant;
  final PlantPhotoEntry? existingEntry;

  @override
  ConsumerState<AiPlantScanSheet> createState() => _AiPlantScanSheetState();
}

class _AiPlantScanSheetState extends ConsumerState<AiPlantScanSheet> {
  final TextEditingController _questionController = TextEditingController();
  late final TextEditingController _locationController;
  bool _isScanning = false;
  String? _errorMessage;
  bool _needsSetup = false;
  AiPlantAnalysis? _analysis;
  String? _matchedSpeciesName;
  String? _previousCheckNote;
  File? _pendingNewPhotoFile;
  String? _targetExistingPhotoId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(
      text: widget.existingEntry?.location ?? widget.plant.location,
    );
    if (widget.existingEntry != null) {
      Future.microtask(() => _scanEntry(widget.existingEntry!));
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSavedPhoto = widget.plant.photoPath != null;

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
                const Icon(
                  Icons.auto_awesome_outlined,
                  color: AppTokens.forestPrimary,
                ),
                const SizedBox(width: AppTokens.spaceSm),
                Expanded(
                  child: Text(
                    'Scan & diagnose ${widget.plant.displayName}',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Container(
              padding: const EdgeInsets.all(AppTokens.spaceSm),
              decoration: BoxDecoration(
                color: AppTokens.surfaceMuted,
                borderRadius: BorderRadius.circular(AppTokens.radiusSm),
              ),
              child: Text(
                'Tips for better AI results: use bright, even light focused on affected leaves or soil, and share watering/light history or tap a quick focus prompt below.',
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppTokens.spaceSm),
            TextField(
              controller: _locationController,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Photo location',
                hintText: 'e.g. Living room window or Location 01',
              ),
            ),
            const SizedBox(height: AppTokens.spaceSm),
            TextField(
              controller: _questionController,
              maxLength: 250,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'AI focus prompt / observations (optional)',
                hintText: 'e.g. Soil stays damp, lower leaves yellowing since moving near AC; suggest maintenance tasks',
              ),
            ),
            Wrap(
              spacing: AppTokens.spaceXs,
              runSpacing: AppTokens.spaceXs,
              children: [
                for (final preset in const [
                  (
                    'Yellow/brown leaves',
                    'Leaves turning yellow or brown at tips/edges — diagnose cause and maintenance tasks',
                  ),
                  (
                    'Pests or spots',
                    'Check closely for insects, webbing, mildew, or leaf spots and recommend care tasks',
                  ),
                  (
                    'Watering & soil',
                    'Assess overwatering vs dryness signs and suggest watering maintenance frequency',
                  ),
                  (
                    'Growth & maintenance',
                    'Review overall health, pruning or repotting needs, and next maintenance steps',
                  ),
                ])
                  ActionChip(
                    label: Text(preset.$1),
                    visualDensity: VisualDensity.compact,
                    onPressed: _isScanning
                        ? null
                        : () => setState(() {
                            _questionController.text = preset.$2;
                          }),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              (widget.plant.notes?.trim().isNotEmpty ?? false)
                  ? 'Also includes your saved plant name, species, location, and notes for more accurate diagnosis.'
                  : 'Includes your plant name and location along with the photo.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Wrap(
              spacing: AppTokens.spaceSm,
              runSpacing: AppTokens.spaceSm,
              children: [
                if (hasSavedPhoto)
                  FilledButton.icon(
                    onPressed: _isScanning ? null : _scanSavedPhoto,
                    icon: const Icon(Icons.image_search_outlined),
                    label: const Text('Scan saved photo'),
                  ),
                OutlinedButton.icon(
                  onPressed: _isScanning
                      ? null
                      : () => _pickAndScan(PhotoSourceKind.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take leaf photo'),
                ),
                OutlinedButton.icon(
                  onPressed: _isScanning
                      ? null
                      : () => _pickAndScan(PhotoSourceKind.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
              ],
            ),
            if (_previousCheckNote != null) ...[
              const SizedBox(height: AppTokens.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppTokens.spaceSm),
                decoration: BoxDecoration(
                  color: AppTokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                ),
                child: Text(
                  'Comparing against previous check: $_previousCheckNote',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
            if (_isScanning) ...[
              const SizedBox(height: AppTokens.spaceLg),
              const Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: AppTokens.spaceMd),
                  Expanded(
                    child: Text('Analyzing photo with your AI model...'),
                  ),
                ],
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: AppTokens.spaceLg),
              Container(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                decoration: BoxDecoration(
                  color: AppTokens.errorContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTokens.errorColor,
                      ),
                    ),
                    if (_needsSetup) ...[
                      const SizedBox(height: AppTokens.spaceXs),
                      TextButton(
                        onPressed: () async {
                          await context.push('/settings/ai');
                          if (mounted) {
                            ref.invalidate(aiConfigProvider);
                            setState(() {
                              _errorMessage = null;
                              _needsSetup = false;
                            });
                          }
                        },
                        child: const Text('Open AI provider setup'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (_analysis != null) ...[
              const SizedBox(height: AppTokens.spaceLg),
              AiAnalysisCard(
                analysis: _analysis!,
                matchedSpeciesName: _matchedSpeciesName,
                primaryActionLabel: _isSaving
                    ? 'Saving...'
                    : (_pendingNewPhotoFile != null
                          ? 'Save photo & progress'
                          : 'Save findings to notes'),
                onPrimaryAction: _isSaving ? null : _saveResult,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _scanEntry(PlantPhotoEntry entry) async {
    final file = await ref
        .read(photoStorageProvider)
        .resolvePhotoFile(entry.photoPath);
    if (file == null || !await file.exists()) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Photo file could not be opened. Try taking a new photo.';
      });
      return;
    }
    _pendingNewPhotoFile = null;
    _targetExistingPhotoId = entry.id;
    await _runScan(file, excludePhotoId: entry.id);
  }

  Future<void> _scanSavedPhoto() async {
    final photos = await ref
        .read(plantPhotoRepositoryProvider)
        .listPhotosForPlant(widget.plant.id);
    final activeLatest = photos.where((p) => !p.isArchived).firstOrNull;
    if (activeLatest != null) {
      await _scanEntry(activeLatest);
      return;
    }

    final file = await ref
        .read(photoStorageProvider)
        .resolvePhotoFile(widget.plant.photoPath);
    if (file == null || !await file.exists()) {
      setState(() {
        _errorMessage =
            'Saved plant photo could not be opened. Try capturing a new photo.';
      });
      return;
    }
    _pendingNewPhotoFile = null;
    _targetExistingPhotoId = null;
    await _runScan(file);
  }

  Future<void> _pickAndScan(PhotoSourceKind source) async {
    try {
      final path = await ref.read(photoPickerProvider).pickImage(source);
      if (path == null || !mounted) return;
      final file = File(path);
      _pendingNewPhotoFile = file;
      _targetExistingPhotoId = null;
      await _runScan(file);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error is AppError
            ? error.message
            : 'Could not pick photo.';
      });
    }
  }

  Future<String?> _buildPreviousContext(String? excludePhotoId) async {
    final photos = await ref
        .read(plantPhotoRepositoryProvider)
        .listPhotosForPlant(widget.plant.id);
    final targetLoc = _locationController.text.trim().toLowerCase();
    final analyzed = photos
        .where((p) => p.hasAnalysis && p.id != excludePhotoId)
        .toList(growable: false);
    if (analyzed.isEmpty) return null;

    final sameLoc = analyzed
        .where((p) => p.location.trim().toLowerCase() == targetLoc)
        .firstOrNull;
    final previous = sameLoc ?? analyzed.first;
    final dateLabel = DateFormat.yMMMd().format(previous.capturedAt.toLocal());
    final summary =
        '$dateLabel (${previous.location}): ${previous.aiHealthSummary}';
    _previousCheckNote = summary;
    return summary;
  }

  Future<void> _runScan(File file, {String? excludePhotoId}) async {
    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _needsSetup = false;
      _previousCheckNote = null;
    });

    try {
      final config = await ref.read(aiConfigRepositoryProvider).loadConfig();
      if (config == null || !config.isConfigured) {
        if (!mounted) return;
        setState(() {
          _isScanning = false;
          _needsSetup = true;
          _errorMessage = 'No AI endpoint is configured yet. Add your API endpoint and key in Settings.';
        });
        return;
      }

      final previousContext = await _buildPreviousContext(excludePhotoId);
      final bytes = await file.readAsBytes();
      final mimeType = HttpPlantAiAnalyzer.mimeTypeForPath(file.path);

      final result = await ref
          .read(plantCareCoordinatorProvider)
          .analyzePlantImage(
            imageBytes: bytes,
            mimeType: mimeType,
            plantName: widget.plant.displayName,
            speciesId: widget.plant.speciesId,
            plantLocation: _locationController.text,
            plantNotes: widget.plant.notes,
            userQuestion: _questionController.text,
            previousAnalysisContext: previousContext,
          );

      // Persist AI result directly onto an existing timeline photo entry.
      if (_targetExistingPhotoId != null) {
        await ref
            .read(plantCareCoordinatorProvider)
            .attachAnalysisToPhoto(
              photoId: _targetExistingPhotoId!,
              analysis: result,
            );
      }

      String? speciesName;
      if (result.matchedSpeciesId != null) {
        final species = await ref
            .read(diagnosisServiceProvider)
            .getSpeciesById(result.matchedSpeciesId!);
        speciesName = species?.commonName;
      }

      if (!mounted) return;
      setState(() {
        _analysis = result;
        _matchedSpeciesName = speciesName;
        _isScanning = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _errorMessage = error is AppError
            ? error.message
            : 'Could not complete AI diagnosis.';
      });
    }
  }

  Future<void> _saveResult() async {
    final analysis = _analysis;
    if (analysis == null) return;

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final coordinator = ref.read(plantCareCoordinatorProvider);

    try {
      final targetLocation = _locationController.text.trim().isEmpty
          ? widget.plant.location
          : _locationController.text.trim();

      if (_pendingNewPhotoFile != null) {
        await coordinator.addPhotoToPlant(
          plantId: widget.plant.id,
          location: targetLocation,
          sourceFilePath: _pendingNewPhotoFile!.path,
          analysis: analysis,
        );
      }

      final summary = analysis.toPlantNoteSummary();
      final existing = widget.plant.notes?.trim() ?? '';
      if (!existing.contains(summary)) {
        final combined = existing.isEmpty ? summary : '$existing\n\n$summary';
        final clipped = combined.length > 1000
            ? combined.substring(0, 1000)
            : combined;
        final draft = PlantDraft.validated(
          displayName: widget.plant.displayName,
          speciesId: widget.plant.speciesId ?? analysis.matchedSpeciesId,
          photoPath: _pendingNewPhotoFile != null
              ? (await ref
                        .read(plantRepositoryProvider)
                        .getPlantById(widget.plant.id))
                    ?.photoPath
              : widget.plant.photoPath,
          location: widget.plant.location,
          notes: clipped,
        );
        await coordinator.updatePlant(plantId: widget.plant.id, draft: draft);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            _pendingNewPhotoFile != null
                ? 'Saved photo & AI progress at $targetLocation.'
                : 'Saved AI findings to plant notes.',
          ),
        ),
      );
    } on StorageLimitExceededError catch (limitError) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      final resolved = await showStorageLimitDialog(
        context,
        ref,
        error: limitError,
      );
      if (resolved && mounted) {
        await _saveResult();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = error is AppError
            ? error.message
            : 'Could not save photo or findings.';
      });
    }
  }
}
