import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/notifications/reminder_scheduler.dart';
import 'package:plant_lover/core/storage/photo_picker.dart';
import 'package:plant_lover/core/storage/photo_storage.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/achievements/data/drift_achievement_service.dart';
import 'package:plant_lover/features/achievements/domain/achievement.dart';
import 'package:plant_lover/features/ai/data/http_plant_ai_analyzer.dart';
import 'package:plant_lover/features/ai/data/secure_ai_config_repository.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/care/data/drift_care_task_repository.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/dashboard/domain/dashboard_grouping.dart';
import 'package:plant_lover/features/diagnosis/data/bundled_species_repository.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';
import 'package:plant_lover/features/plants/data/drift_plant_repository.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';
import 'package:plant_lover/features/settings/data/drift_settings_repository.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final photoStorageProvider = Provider<PhotoStorage>(
  (ref) => AppPrivatePhotoStorage(),
);

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => ImagePickerPhotoPicker(),
);

final diagnosisServiceProvider = Provider<DiagnosisService>(
  (ref) => BundledSpeciesRepository(),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(),
);

final plantRepositoryProvider = Provider<PlantRepository>((ref) {
  return DriftPlantRepository(
    database: ref.watch(appDatabaseProvider),
    photoStorage: ref.watch(photoStorageProvider),
    clock: ref.watch(clockProvider),
  );
});

final plantPhotoRepositoryProvider = Provider<PlantPhotoRepository>((ref) {
  return DriftPlantPhotoRepository(
    database: ref.watch(appDatabaseProvider),
    photoStorage: ref.watch(photoStorageProvider),
    clock: ref.watch(clockProvider),
  );
});

final careTaskRepositoryProvider = Provider<CareTaskRepository>((ref) {
  return DriftCareTaskRepository(
    database: ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  );
});

final achievementServiceProvider = Provider<AchievementService>((ref) {
  return DriftAchievementService(
    database: ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return DriftSettingsRepository(database: ref.watch(appDatabaseProvider));
});

final aiConfigRepositoryProvider = Provider<AiConfigRepository>(
  (ref) => SecureAiConfigRepository(),
);

final plantAiAnalyzerProvider = Provider<PlantAiAnalyzer>(
  (ref) => HttpPlantAiAnalyzer(),
);

final aiConfigProvider = FutureProvider<AiProviderConfig?>((ref) async {
  return ref.watch(aiConfigRepositoryProvider).loadConfig();
});

final resolvedPhotoFileProvider = FutureProvider.family<File?, String>((
  ref,
  relativePath,
) async {
  return ref.watch(photoStorageProvider).resolvePhotoFile(relativePath);
});

final allSpeciesProvider = FutureProvider<List<Species>>((ref) async {
  return ref.watch(diagnosisServiceProvider).listAllSpecies();
});

final speciesByIdProvider = FutureProvider.family<Species?, String>((
  ref,
  speciesId,
) async {
  return ref.watch(diagnosisServiceProvider).getSpeciesById(speciesId);
});

final allPlantsProvider = StreamProvider<List<Plant>>((ref) {
  return ref.watch(plantRepositoryProvider).observeAllPlants();
});

final plantByIdProvider = StreamProvider.family<Plant?, String>((ref, plantId) {
  return ref.watch(plantRepositoryProvider).observePlantById(plantId);
});

final photosForPlantProvider =
    StreamProvider.family<List<PlantPhotoEntry>, String>((ref, plantId) {
      return ref
          .watch(plantPhotoRepositoryProvider)
          .observePhotosForPlant(plantId);
    });

final storageUsageProvider = StreamProvider<StorageUsageSummary>((ref) {
  return ref.watch(plantPhotoRepositoryProvider).observeStorageUsage();
});

final allCareTasksProvider = StreamProvider<List<CareTask>>((ref) {
  return ref.watch(careTaskRepositoryProvider).observeAllTasks();
});

final tasksForPlantProvider = StreamProvider.family<List<CareTask>, String>((
  ref,
  plantId,
) {
  return ref.watch(careTaskRepositoryProvider).observeTasksForPlant(plantId);
});

final completionsForPlantProvider =
    StreamProvider.family<List<CareCompletion>, String>((ref, plantId) {
      return ref
          .watch(careTaskRepositoryProvider)
          .observeCompletionsForPlant(plantId);
    });

final achievementsProvider = StreamProvider<List<AchievementStatus>>((ref) {
  return ref.watch(achievementServiceProvider).observeAchievements();
});

final appSettingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).observeSettings();
});

final notificationPermissionProvider =
    FutureProvider<NotificationPermissionState>((ref) async {
      return ref.watch(reminderSchedulerProvider).checkPermissionStatus();
    });

final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final plantsAsync = ref.watch(allPlantsProvider);
  final tasksAsync = ref.watch(allCareTasksProvider);
  final clock = ref.watch(clockProvider);

  if (plantsAsync.hasError) {
    return AsyncValue.error(plantsAsync.error!, plantsAsync.stackTrace!);
  }
  if (tasksAsync.hasError) {
    return AsyncValue.error(tasksAsync.error!, tasksAsync.stackTrace!);
  }
  if (plantsAsync.isLoading || tasksAsync.isLoading) {
    return const AsyncValue.loading();
  }

  return AsyncValue.data(
    buildDashboardSummary(
      plants: plantsAsync.requireValue,
      tasks: tasksAsync.requireValue,
      nowUtc: clock.nowUtc(),
    ),
  );
});

/// Outcome returned to UI after a mutation, carrying newly unlocked
/// achievements and any non-fatal side-effect warnings (e.g. reminders).
final class ActionOutcome<T> {
  const ActionOutcome({
    required this.value,
    this.newlyUnlocked = const [],
    this.warningMessage,
  });

  final T value;
  final List<AchievementDefinition> newlyUnlocked;
  final String? warningMessage;
}

final plantCareCoordinatorProvider = Provider<PlantCareCoordinator>((ref) {
  return PlantCareCoordinator(ref);
});

/// Coordinates transactional persistence with non-blocking achievement evaluation
/// and local reminder synchronization.
final class PlantCareCoordinator {
  PlantCareCoordinator(this._ref);

  final Ref _ref;

  Future<List<AchievementDefinition>> _evaluateAchievementsSafely() async {
    try {
      return await _ref.read(achievementServiceProvider).evaluateAndUnlock();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Achievement evaluation deferred: $error');
      }
      return const [];
    }
  }

  /// Checks active storage quota before importing a photo into app-private storage.
  Future<({String relativePath, int sizeBytes})> checkQuotaAndImportPhoto(
    String sourceFilePath,
  ) async {
    final storage = _ref.read(photoStorageProvider);
    final incomingBytes = await storage.measureSourceFileBytes(sourceFilePath);
    final usage = await _ref
        .read(plantPhotoRepositoryProvider)
        .getStorageUsage();
    if (usage.activeBytes + incomingBytes > usage.limitBytes) {
      throw StorageLimitExceededError(
        activeBytes: usage.activeBytes,
        limitBytes: usage.limitBytes,
        incomingBytes: incomingBytes,
      );
    }
    final relativePath = await storage.importPhoto(sourceFilePath);
    return (relativePath: relativePath, sizeBytes: incomingBytes);
  }

  /// Creates a plant and, if [species] is provided and [createDefaultTasks] is
  /// true, generates its default care tasks from the bundled species templates.
  /// Unknown species never fabricate default tasks.
  Future<ActionOutcome<Plant>> createPlant({
    required PlantDraft draft,
    Species? species,
    bool createDefaultTasks = true,
    int initialPhotoSizeBytes = 0,
    AiPlantAnalysis? initialPhotoAnalysis,
  }) async {
    final settings = await _ref.read(settingsRepositoryProvider).getSettings();
    final nowUtc = _ref.read(clockProvider).nowUtc();

    final initialTasks = <CareTaskDraft>[];
    if (species != null && createDefaultTasks) {
      for (final template in species.defaultTasks) {
        final nextDueAt = template.intervalDays == null
            ? null
            : initialDueInstantUtc(
                nowUtc: nowUtc,
                remindersEnabled: settings.remindersEnabled,
                reminderHour: settings.reminderHour,
                reminderMinute: settings.reminderMinute,
              );
        initialTasks.add(
          CareTaskDraft.validated(
            plantId: 'pending',
            title: template.title,
            taskType: template.taskType,
            instructions: template.instructions,
            intervalDays: template.intervalDays,
            nextDueAt: nextDueAt,
            reminderEnabled: settings.remindersEnabled && nextDueAt != null,
          ),
        );
      }
    }

    final created = await _ref
        .read(plantRepositoryProvider)
        .createPlant(
          draft,
          initialTasks: initialTasks,
          initialPhotoSizeBytes: initialPhotoSizeBytes,
          initialPhotoAnalysis: initialPhotoAnalysis,
        );

    String? warning;
    if (settings.remindersEnabled && initialTasks.isNotEmpty) {
      try {
        final tasks = await _ref
            .read(careTaskRepositoryProvider)
            .observeTasksForPlant(created.id)
            .first;
        final scheduler = _ref.read(reminderSchedulerProvider);
        for (final task in tasks) {
          await scheduler.syncTaskReminder(
            task: task,
            plant: created,
            settings: settings,
            nowUtc: nowUtc,
          );
        }
      } catch (_) {
        warning = 'Plant saved, but local reminders could not be scheduled right now.';
      }
    }

    final unlocked = await _evaluateAchievementsSafely();
    return ActionOutcome(
      value: created,
      newlyUnlocked: unlocked,
      warningMessage: warning,
    );
  }

  Future<ActionOutcome<Plant>> updatePlant({
    required String plantId,
    required PlantDraft draft,
    int newPhotoSizeBytes = 0,
    AiPlantAnalysis? newPhotoAnalysis,
  }) async {
    final updated = await _ref
        .read(plantRepositoryProvider)
        .updatePlant(
          plantId,
          draft,
          newPhotoSizeBytes: newPhotoSizeBytes,
          newPhotoAnalysis: newPhotoAnalysis,
        );

    String? warning;
    try {
      final settings = await _ref
          .read(settingsRepositoryProvider)
          .getSettings();
      if (settings.remindersEnabled) {
        final tasks = await _ref
            .read(careTaskRepositoryProvider)
            .observeTasksForPlant(plantId)
            .first;
        final scheduler = _ref.read(reminderSchedulerProvider);
        final nowUtc = _ref.read(clockProvider).nowUtc();
        for (final task in tasks) {
          await scheduler.syncTaskReminder(
            task: task,
            plant: updated,
            settings: settings,
            nowUtc: nowUtc,
          );
        }
      }
    } catch (_) {
      warning =
          'Plant updated, but reminders could not be refreshed right now.';
    }

    final unlocked = await _evaluateAchievementsSafely();
    return ActionOutcome(
      value: updated,
      newlyUnlocked: unlocked,
      warningMessage: warning,
    );
  }

  Future<String?> deletePlant(String plantId) async {
    final tasks = await _ref
        .read(careTaskRepositoryProvider)
        .observeTasksForPlant(plantId)
        .first;
    final taskIds = tasks.map((t) => t.id).toList(growable: false);

    await _ref.read(plantRepositoryProvider).deletePlant(plantId);

    try {
      await _ref.read(reminderSchedulerProvider).cancelPlantReminders(taskIds);
      return null;
    } catch (_) {
      return 'Plant deleted, though pending notification cleanup could not complete.';
    }
  }

  Future<ActionOutcome<CompleteTaskResult>> completeTask({
    required String taskId,
    String? note,
  }) async {
    final result = await _ref
        .read(careTaskRepositoryProvider)
        .completeTask(taskId: taskId, note: note);

    String? warning;
    try {
      final settings = await _ref
          .read(settingsRepositoryProvider)
          .getSettings();
      final plant = await _ref
          .read(plantRepositoryProvider)
          .getPlantById(result.updatedTask.plantId);
      await _ref
          .read(reminderSchedulerProvider)
          .syncTaskReminder(
            task: result.updatedTask,
            plant: plant,
            settings: settings,
            nowUtc: _ref.read(clockProvider).nowUtc(),
          );
    } catch (_) {
      warning = 'Care recorded, but the next reminder could not be scheduled.';
    }

    final unlocked = await _evaluateAchievementsSafely();
    return ActionOutcome(
      value: result,
      newlyUnlocked: unlocked,
      warningMessage: warning,
    );
  }

  Future<ActionOutcome<CareTask>> createTask(CareTaskDraft draft) async {
    final created = await _ref
        .read(careTaskRepositoryProvider)
        .createTask(draft);
    final warning = await _syncSingleTaskSafely(created);
    return ActionOutcome(value: created, warningMessage: warning);
  }

  Future<ActionOutcome<CareTask>> updateTask(
    String taskId,
    CareTaskDraft draft,
  ) async {
    final updated = await _ref
        .read(careTaskRepositoryProvider)
        .updateTask(taskId, draft);
    final warning = await _syncSingleTaskSafely(updated);
    return ActionOutcome(value: updated, warningMessage: warning);
  }

  Future<String?> deleteTask(String taskId) async {
    await _ref.read(careTaskRepositoryProvider).deleteTask(taskId);
    try {
      await _ref.read(reminderSchedulerProvider).cancelTaskReminder(taskId);
      return null;
    } catch (_) {
      return 'Task deleted, though its reminder could not be cancelled.';
    }
  }

  Future<String?> _syncSingleTaskSafely(CareTask task) async {
    try {
      final settings = await _ref
          .read(settingsRepositoryProvider)
          .getSettings();
      final plant = await _ref
          .read(plantRepositoryProvider)
          .getPlantById(task.plantId);
      await _ref
          .read(reminderSchedulerProvider)
          .syncTaskReminder(
            task: task,
            plant: plant,
            settings: settings,
            nowUtc: _ref.read(clockProvider).nowUtc(),
          );
      return null;
    } catch (_) {
      return 'Task saved, but reminder scheduling failed.';
    }
  }

  Future<String?> updateSettingsAndReconcile(AppSettings newSettings) async {
    await _ref.read(settingsRepositoryProvider).updateSettings(newSettings);
    try {
      final plants = await _ref.read(plantRepositoryProvider).listAllPlants();
      final tasks = await _ref.read(careTaskRepositoryProvider).listAllTasks();
      await _ref
          .read(reminderSchedulerProvider)
          .reconcileAll(
            settings: newSettings,
            tasks: tasks,
            plantsById: {for (final p in plants) p.id: p},
            nowUtc: _ref.read(clockProvider).nowUtc(),
          );
      return null;
    } catch (_) {
      return 'Settings saved, but reminders could not be updated right now.';
    }
  }

  /// Adds a new photo entry to a plant's location-specific history and
  /// evaluates achievements.
  Future<ActionOutcome<PlantPhotoEntry>> addPhotoToPlant({
    required String plantId,
    required String location,
    required String sourceFilePath,
    AiPlantAnalysis? analysis,
  }) async {
    final imported = await checkQuotaAndImportPhoto(sourceFilePath);
    try {
      final entry = await _ref
          .read(plantPhotoRepositoryProvider)
          .addPhotoToPlant(
            plantId: plantId,
            location: location,
            photoPath: imported.relativePath,
            sizeBytes: imported.sizeBytes,
            analysis: analysis,
          );
      final unlocked = await _evaluateAchievementsSafely();
      return ActionOutcome(value: entry, newlyUnlocked: unlocked);
    } catch (_) {
      try {
        await _ref
            .read(photoStorageProvider)
            .deletePhoto(imported.relativePath);
      } catch (_) {}
      rethrow;
    }
  }

  Future<PlantPhotoEntry> attachAnalysisToPhoto({
    required String photoId,
    required AiPlantAnalysis analysis,
  }) {
    return _ref
        .read(plantPhotoRepositoryProvider)
        .attachAnalysisToPhoto(photoId: photoId, analysis: analysis);
  }

  Future<void> increaseStorageLimitMb(int newLimitMb) async {
    final current = await _ref.read(settingsRepositoryProvider).getSettings();
    await _ref
        .read(settingsRepositoryProvider)
        .updateSettings(current.copyWith(storageLimitMb: newLimitMb));
  }

  Future<int> archiveOlderPhotos({int keepLatestPerPlant = 1}) {
    return _ref
        .read(plantPhotoRepositoryProvider)
        .archiveOlderPhotos(keepLatestPerPlant: keepLatestPerPlant);
  }

  Future<int> clearOlderActivePhotos({int keepLatestPerPlant = 1}) {
    return _ref
        .read(plantPhotoRepositoryProvider)
        .clearOlderActivePhotos(keepLatestPerPlant: keepLatestPerPlant);
  }

  Future<int> clearArchivedPhotos() {
    return _ref.read(plantPhotoRepositoryProvider).clearArchivedPhotos();
  }

  Future<void> clearPhoto(String photoId) {
    return _ref.read(plantPhotoRepositoryProvider).clearPhoto(photoId);
  }

  Future<AiPlantAnalysis> analyzePlantImage({
    required Uint8List imageBytes,
    required String mimeType,
    String? plantName,
    Species? selectedSpecies,
    String? speciesId,
    String? plantLocation,
    String? plantNotes,
    String? userQuestion,
    String? previousAnalysisContext,
  }) async {
    final config = await _ref.read(aiConfigRepositoryProvider).loadConfig();
    if (config == null || !config.isConfigured) {
      throw const AiServiceError(
        'Configure an AI endpoint and API key in Settings first.',
      );
    }
    final catalogue = await _ref
        .read(diagnosisServiceProvider)
        .listAllSpecies();
    final resolvedSpecies =
        selectedSpecies ??
        (speciesId == null
            ? null
            : catalogue.where((s) => s.id == speciesId).firstOrNull);
    String? speciesSummary;
    if (resolvedSpecies != null) {
      final sci = resolvedSpecies.scientificName?.trim();
      final sciPart = (sci != null && sci.isNotEmpty) ? ' ($sci)' : '';
      final desc = resolvedSpecies.shortDescription.trim();
      speciesSummary = desc.isEmpty
          ? '${resolvedSpecies.commonName}$sciPart'
          : '${resolvedSpecies.commonName}$sciPart — $desc';
    }
    return _ref
        .read(plantAiAnalyzerProvider)
        .analyzePlantPhoto(
          config: config,
          imageBytes: imageBytes,
          mimeType: mimeType,
          bundledCatalogue: catalogue,
          plantName: plantName,
          plantSpecies: speciesSummary,
          plantLocation: plantLocation,
          plantNotes: plantNotes,
          userQuestion: userQuestion,
          previousAnalysisContext: previousAnalysisContext,
        );
  }

  Future<void> runStartupReconciliation() async {
    await _evaluateAchievementsSafely();
    try {
      final settings = await _ref
          .read(settingsRepositoryProvider)
          .getSettings();
      final plants = await _ref.read(plantRepositoryProvider).listAllPlants();
      final tasks = await _ref.read(careTaskRepositoryProvider).listAllTasks();
      await _ref
          .read(reminderSchedulerProvider)
          .reconcileAll(
            settings: settings,
            tasks: tasks,
            plantsById: {for (final p in plants) p.id: p},
            nowUtc: _ref.read(clockProvider).nowUtc(),
          );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Startup reminder reconciliation skipped: $error');
      }
    }
  }
}
