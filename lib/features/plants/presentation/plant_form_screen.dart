import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/storage/photo_picker.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/core/widgets/plant_photo.dart';
import 'package:plant_lover/features/ai/data/http_plant_ai_analyzer.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/ai/presentation/ai_analysis_sheet.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';
import 'package:plant_lover/features/diagnosis/presentation/capture_guidance_card.dart';
import 'package:plant_lover/features/diagnosis/presentation/species_picker_screen.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/presentation/storage_limit_dialog.dart';

/// Add or edit a household plant, with guided photo capture and species picker.
class PlantFormScreen extends ConsumerStatefulWidget {
  const PlantFormScreen({super.key, this.plantId});

  final String? plantId;

  bool get isEditing => plantId != null;

  @override
  ConsumerState<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends ConsumerState<PlantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  Species? _selectedSpecies;
  bool _createDefaultTasks = true;

  /// Existing relative path stored in DB when editing.
  String? _existingPhotoPath;

  /// Newly picked temporary file path (imported on save).
  String? _pendingSourcePhotoPath;

  String? _photoError;
  String? _saveError;
  bool _isLoading = false;
  bool _loadedExisting = false;
  String? _loadError;
  bool _isSaving = false;
  bool _isAnalyzing = false;
  String? _aiError;
  AiPlantAnalysis? _aiAnalysis;
  Species? _aiMatchedSpecies;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadExistingPlant();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingPlant() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final plant = await ref
          .read(plantRepositoryProvider)
          .getPlantById(widget.plantId!);
      if (!mounted) return;
      if (plant == null) {
        setState(() {
          _loadError = 'This plant could not be found.';
          _isLoading = false;
        });
        return;
      }
      Species? species;
      if (plant.speciesId != null) {
        species = await ref
            .read(diagnosisServiceProvider)
            .getSpeciesById(plant.speciesId!);
      }
      if (!mounted) return;
      _nameController.text = plant.displayName;
      _locationController.text = plant.location;
      _notesController.text = plant.notes ?? '';
      _existingPhotoPath = plant.photoPath;
      _selectedSpecies = species;
      _loadedExisting = true;
      setState(() => _isLoading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error is AppError
            ? error.message
            : 'Could not load plant details.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAnyPhoto =
        _pendingSourcePhotoPath != null || _existingPhotoPath != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit plant' : 'Add plant'),
      ),
      body: _isLoading && !_loadedExisting
          ? const AppLoadingView(label: 'Loading plant details...')
          : _loadError != null
          ? AppErrorView(
              title: 'Unable to open plant',
              message: _loadError!,
              onRetry: _loadExistingPlant,
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.spaceLg),
                children: [
                  // Photo capture & preview
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              _buildPhotoPreview(),
                              const SizedBox(width: AppTokens.spaceLg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Plant photo (optional)',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: AppTokens.spaceXs),
                                    Text(
                                      'Saved privately on this device.',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTokens.spaceMd),
                          Wrap(
                            spacing: AppTokens.spaceSm,
                            runSpacing: AppTokens.spaceSm,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _isSaving
                                    ? null
                                    : () => _pickPhoto(PhotoSourceKind.camera),
                                icon: const Icon(Icons.photo_camera_outlined),
                                label: const Text('Take photo'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _isSaving
                                    ? null
                                    : () => _pickPhoto(PhotoSourceKind.gallery),
                                icon: const Icon(Icons.photo_library_outlined),
                                label: const Text('Gallery'),
                              ),
                              if (hasAnyPhoto)
                                TextButton.icon(
                                  onPressed: (_isSaving || _isAnalyzing)
                                      ? null
                                      : () => setState(() {
                                          _pendingSourcePhotoPath = null;
                                          _existingPhotoPath = null;
                                          _photoError = null;
                                          _aiAnalysis = null;
                                          _aiMatchedSpecies = null;
                                          _aiError = null;
                                        }),
                                  icon: const Icon(Icons.close),
                                  label: const Text('Remove'),
                                ),
                            ],
                          ),
                          if (hasAnyPhoto) ...[
                            const SizedBox(height: AppTokens.spaceMd),
                            FilledButton.tonalIcon(
                              onPressed: (_isSaving || _isAnalyzing)
                                  ? null
                                  : _analyzePhotoWithAi,
                              icon: _isAnalyzing
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.auto_awesome_outlined),
                              label: Text(
                                _isAnalyzing
                                    ? 'Analyzing photo...'
                                    : 'Analyze photo with AI',
                              ),
                            ),
                            const SizedBox(height: AppTokens.spaceXs),
                            Text(
                              'Uses this photo plus any plant name, species, location, or notes you enter below (or photo alone if unknown).',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                          if (_aiError != null) ...[
                            const SizedBox(height: AppTokens.spaceMd),
                            Container(
                              padding: const EdgeInsets.all(AppTokens.spaceMd),
                              decoration: BoxDecoration(
                                color: AppTokens.errorContainer,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusMd,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _aiError!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppTokens.errorColor,
                                    ),
                                  ),
                                  const SizedBox(height: AppTokens.spaceXs),
                                  TextButton(
                                    onPressed: _openAiSettings,
                                    child: const Text(
                                      'Configure AI in Settings',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_photoError != null) ...[
                            const SizedBox(height: AppTokens.spaceMd),
                            Container(
                              padding: const EdgeInsets.all(AppTokens.spaceMd),
                              decoration: BoxDecoration(
                                color: AppTokens.warningBg,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusMd,
                                ),
                              ),
                              child: Text(
                                _photoError!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppTokens.warningFg,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  if (_aiAnalysis != null) ...[
                    AiAnalysisCard(
                      analysis: _aiAnalysis!,
                      matchedSpeciesName: _aiMatchedSpecies?.commonName,
                      primaryActionLabel: 'Apply to plant',
                      onPrimaryAction: _applyAiAnalysis,
                      secondaryActionLabel: 'Dismiss',
                      onSecondaryAction: () => setState(() {
                        _aiAnalysis = null;
                        _aiMatchedSpecies = null;
                      }),
                    ),
                    const SizedBox(height: AppTokens.spaceMd),
                  ],
                  const CaptureGuidanceCard(),
                  const SizedBox(height: AppTokens.spaceLg),

                  // Species selection
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.eco_outlined,
                            color: AppTokens.forestPrimary,
                          ),
                          title: Text(
                            _selectedSpecies?.commonName ??
                                "I don't know (Species unknown)",
                          ),
                          subtitle: Text(
                            _selectedSpecies?.scientificName ?? 'Tap to search the bundled species guide or keep unknown',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _isSaving ? null : _openSpeciesPicker,
                        ),
                        if (!widget.isEditing && _selectedSpecies != null) ...[
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text(
                              'Create recommended starting tasks',
                            ),
                            subtitle: Text(
                              _selectedSpecies!.defaultTasks.isEmpty
                                  ? 'No default templates for this species.'
                                  : 'Adds ${_selectedSpecies!.defaultTasks.length} suggested tasks you can edit or delete anytime.',
                            ),
                            value: _createDefaultTasks,
                            onChanged: _selectedSpecies!.defaultTasks.isEmpty
                                ? null
                                : (val) =>
                                      setState(() => _createDefaultTasks = val),
                          ),
                        ],
                        if (!widget.isEditing && _selectedSpecies == null) ...[
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.all(AppTokens.spaceMd),
                            child: Text(
                              'Unknown species can be saved without a preset schedule. You can add custom care tasks on the plant page anytime.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceLg),

                  // Plant fields
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      labelText: 'Plant name *',
                      hintText: 'e.g. Living room Monstera',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Plant name is required.';
                      }
                      if (trimmed.length > 60) {
                        return 'Plant name must be 60 characters or fewer.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  Builder(
                    builder: (context) {
                      final allPlants =
                          ref.watch(allPlantsProvider).value ?? const <Plant>[];
                      final nextDefault = generateUniqueDefaultLocation(
                        allPlants
                            .where((p) => p.id != widget.plantId)
                            .map((p) => p.location),
                      );
                      return TextFormField(
                        controller: _locationController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 80,
                        decoration: InputDecoration(
                          labelText: 'Location (auto-assigned if blank)',
                          hintText: 'e.g. East window shelf',
                          helperText:
                              'Required on save. Leave blank to auto-assign "$nextDefault".',
                          helperMaxLines: 2,
                        ),
                        validator: (value) {
                          if (value != null && value.trim().length > 80) {
                            return 'Location must be 80 characters or fewer.';
                          }
                          return null;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  TextFormField(
                    controller: _notesController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'Potting mix, light observations, repotting history...',
                    ),
                    validator: (value) {
                      if (value != null && value.trim().length > 1000) {
                        return 'Notes must be 1000 characters or fewer.';
                      }
                      return null;
                    },
                  ),

                  if (_saveError != null) ...[
                    const SizedBox(height: AppTokens.spaceMd),
                    Container(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      decoration: BoxDecoration(
                        color: AppTokens.errorContainer,
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      ),
                      child: Text(
                        _saveError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTokens.errorColor,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.spaceXl),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _savePlant,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      widget.isEditing ? 'Save changes' : 'Save plant',
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPhotoPreview() {
    if (_pendingSourcePhotoPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Image.file(
          File(_pendingSourcePhotoPath!),
          width: 76,
          height: 76,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const PlantPhoto(relativePath: null, size: 76),
        ),
      );
    }
    return PlantPhoto(relativePath: _existingPhotoPath, size: 76);
  }

  Future<void> _pickPhoto(PhotoSourceKind source) async {
    setState(() => _photoError = null);
    try {
      final path = await ref.read(photoPickerProvider).pickImage(source);
      if (path == null || !mounted) return;
      setState(() {
        _pendingSourcePhotoPath = path;
        _aiAnalysis = null;
        _aiMatchedSpecies = null;
        _aiError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _photoError = error is AppError ? error.message : 'Could not select photo. You can still save the plant without a photo.';
      });
    }
  }

  Future<void> _openAiSettings() async {
    await context.push('/settings/ai');
    if (mounted) {
      ref.invalidate(aiConfigProvider);
    }
  }

  Future<void> _analyzePhotoWithAi() async {
    setState(() {
      _aiError = null;
      _isAnalyzing = true;
    });

    try {
      final config = await ref.read(aiConfigRepositoryProvider).loadConfig();
      if (config == null || !config.isConfigured) {
        if (!mounted) return;
        setState(() => _isAnalyzing = false);
        final goToSettings = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Configure AI provider'),
            content: const Text(
              'Add your own ChatGPT/OpenAI, Google Gemini, Anthropic, or custom API endpoint and key to scan plant photos.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Not now'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Open AI setup'),
              ),
            ],
          ),
        );
        if (goToSettings == true && mounted) {
          await _openAiSettings();
        }
        return;
      }

      File? photoFile;
      if (_pendingSourcePhotoPath != null) {
        photoFile = File(_pendingSourcePhotoPath!);
      } else if (_existingPhotoPath != null) {
        photoFile = await ref
            .read(photoStorageProvider)
            .resolvePhotoFile(_existingPhotoPath);
      }
      if (photoFile == null || !await photoFile.exists()) {
        throw const PhotoStorageError('Could not read the selected photo.');
      }

      final bytes = await photoFile.readAsBytes();
      final mimeType = HttpPlantAiAnalyzer.mimeTypeForPath(photoFile.path);

      final analysis = await ref
          .read(plantCareCoordinatorProvider)
          .analyzePlantImage(
            imageBytes: bytes,
            mimeType: mimeType,
            plantName: _nameController.text,
            selectedSpecies: _selectedSpecies,
            plantLocation: _locationController.text,
            plantNotes: _notesController.text,
          );

      Species? matchedSpecies;
      if (analysis.matchedSpeciesId != null) {
        matchedSpecies = await ref
            .read(diagnosisServiceProvider)
            .getSpeciesById(analysis.matchedSpeciesId!);
      }

      if (!mounted) return;
      setState(() {
        _aiAnalysis = analysis;
        _aiMatchedSpecies = matchedSpecies;
        _isAnalyzing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _aiError = error is AppError
            ? error.message
            : 'Could not analyze photo right now.';
        _isAnalyzing = false;
      });
    }
  }

  void _applyAiAnalysis() {
    final analysis = _aiAnalysis;
    if (analysis == null) return;
    setState(() {
      if (_aiMatchedSpecies != null) {
        _selectedSpecies = _aiMatchedSpecies;
      }
      if (_nameController.text.trim().isEmpty &&
          analysis.identifiedName.toLowerCase() != 'unknown houseplant') {
        _nameController.text = analysis.identifiedName;
      }
      final summary = analysis.toPlantNoteSummary();
      final existingNotes = _notesController.text.trim();
      if (!existingNotes.contains(summary)) {
        final combined = existingNotes.isEmpty
            ? summary
            : '$existingNotes\n\n$summary';
        _notesController.text = combined.length > 1000
            ? combined.substring(0, 1000)
            : combined;
      }
    });
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text('Applied AI scan insights to plant form.')),
    );
  }

  Future<void> _openSpeciesPicker() async {
    final result = await context.push<SpeciesPickerResult>(
      '/species-picker',
      extra: _selectedSpecies?.id,
    );
    if (result == null || !mounted) return;
    setState(() {
      _selectedSpecies = result.isUnknown ? null : result.species;
      if (!widget.isEditing && _nameController.text.trim().isEmpty) {
        if (result.species != null) {
          _nameController.text = result.species!.commonName;
        }
      }
    });
  }

  Future<void> _savePlant() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final photoStorage = ref.read(photoStorageProvider);
    final coordinator = ref.read(plantCareCoordinatorProvider);
    String? newlyImportedPhotoPath;
    try {
      var targetPhotoPath = _existingPhotoPath;
      var newPhotoSizeBytes = 0;
      if (_pendingSourcePhotoPath != null) {
        final imported = await coordinator.checkQuotaAndImportPhoto(
          _pendingSourcePhotoPath!,
        );
        newlyImportedPhotoPath = imported.relativePath;
        targetPhotoPath = imported.relativePath;
        newPhotoSizeBytes = imported.sizeBytes;
      }

      final draft = PlantDraft.validated(
        displayName: _nameController.text,
        speciesId: _selectedSpecies?.id,
        photoPath: targetPhotoPath,
        location: _locationController.text,
        notes: _notesController.text,
      );

      final outcome = widget.isEditing
          ? await coordinator.updatePlant(
              plantId: widget.plantId!,
              draft: draft,
              newPhotoSizeBytes: newPhotoSizeBytes,
              newPhotoAnalysis: _aiAnalysis,
            )
          : await coordinator.createPlant(
              draft: draft,
              species: _selectedSpecies,
              createDefaultTasks: _createDefaultTasks,
              initialPhotoSizeBytes: newPhotoSizeBytes,
              initialPhotoAnalysis: _aiAnalysis,
            );

      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Updated "${outcome.value.displayName}".'
                : 'Saved "${outcome.value.displayName}".',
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

      context.go('/plants/${outcome.value.id}');
    } on StorageLimitExceededError catch (limitError) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      final resolved = await showStorageLimitDialog(
        context,
        ref,
        error: limitError,
      );
      if (resolved && mounted) {
        await _savePlant();
      }
    } catch (error) {
      if (newlyImportedPhotoPath != null) {
        try {
          await photoStorage.deletePhoto(newlyImportedPhotoPath);
        } catch (_) {
          // Best-effort rollback of unreferenced imported photo.
        }
      }
      if (!mounted) return;
      setState(() {
        _saveError = error is AppError
            ? error.message
            : 'Could not save the plant. Your input has been preserved.';
        _isSaving = false;
      });
    }
  }
}
