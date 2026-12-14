import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/storage/photo_storage.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';
import 'package:uuid/uuid.dart';

/// Drift-backed implementation of [PlantRepository].
final class DriftPlantRepository implements PlantRepository {
  DriftPlantRepository({
    required AppDatabase database,
    required this._photoStorage,
    Clock? clock,
    Uuid? uuid,
  }) : _db = database,
       _clock = clock ?? const SystemClock(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final PhotoStorage _photoStorage;
  final Clock _clock;
  final Uuid _uuid;

  Plant _mapRow(PlantRow row) {
    return Plant(
      id: row.id,
      displayName: row.displayName,
      speciesId: row.speciesId,
      photoPath: row.photoPath,
      location: row.location,
      notes: row.notes,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  @override
  Stream<List<Plant>> observeAllPlants() {
    final query = _db.select(_db.plants)
      ..orderBy([
        (t) => OrderingTerm(expression: t.displayName.lower()),
        (t) => OrderingTerm(expression: t.createdAt),
      ]);
    return query.watch().map(
      (rows) => rows.map(_mapRow).toList(growable: false),
    );
  }

  @override
  Future<List<Plant>> listAllPlants() async {
    try {
      final query = _db.select(_db.plants)
        ..orderBy([
          (t) => OrderingTerm(expression: t.displayName.lower()),
          (t) => OrderingTerm(expression: t.createdAt),
        ]);
      final rows = await query.get();
      return rows.map(_mapRow).toList(growable: false);
    } catch (error) {
      throw DatabaseError('Could not load saved plants.', cause: error);
    }
  }

  @override
  Future<Plant?> getPlantById(String plantId) async {
    try {
      final row = await (_db.select(
        _db.plants,
      )..where((t) => t.id.equals(plantId))).getSingleOrNull();
      return row == null ? null : _mapRow(row);
    } catch (error) {
      throw DatabaseError('Could not load plant details.', cause: error);
    }
  }

  @override
  Stream<Plant?> observePlantById(String plantId) {
    return (_db.select(_db.plants)..where((t) => t.id.equals(plantId)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapRow(row));
  }

  Future<String> _resolveUniqueLocation({String? excludePlantId}) async {
    final query = _db.select(_db.plants);
    if (excludePlantId != null) {
      query.where((t) => t.id.equals(excludePlantId).not());
    }
    final rows = await query.get();
    return generateUniqueDefaultLocation(rows.map((r) => r.location));
  }

  @override
  Future<Plant> createPlant(
    PlantDraft draft, {
    List<CareTaskDraft> initialTasks = const [],
    int initialPhotoSizeBytes = 0,
    AiPlantAnalysis? initialPhotoAnalysis,
  }) async {
    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;
    final plantId = _uuid.v4();

    try {
      late final String resolvedLocation;
      await _db.transaction(() async {
        resolvedLocation = draft.location ?? await _resolveUniqueLocation();

        await _db
            .into(_db.plants)
            .insert(
              PlantsCompanion.insert(
                id: plantId,
                displayName: draft.displayName,
                speciesId: Value(draft.speciesId),
                photoPath: Value(draft.photoPath),
                location: resolvedLocation,
                notes: Value(draft.notes),
                createdAt: nowMillis,
                updatedAt: nowMillis,
              ),
            );

        if (draft.photoPath != null) {
          await _db
              .into(_db.plantPhotos)
              .insert(
                PlantPhotosCompanion.insert(
                  id: _uuid.v4(),
                  plantId: plantId,
                  plantNameSnapshot: draft.displayName,
                  location: resolvedLocation,
                  photoPath: draft.photoPath!,
                  sizeBytes: Value(initialPhotoSizeBytes),
                  capturedAt: nowMillis,
                  aiIdentifiedName: Value(initialPhotoAnalysis?.identifiedName),
                  aiConfidence: Value(initialPhotoAnalysis?.confidence.name),
                  aiHealthSummary: Value(initialPhotoAnalysis?.healthSummary),
                  aiPossibleIssues: Value(
                    initialPhotoAnalysis == null
                        ? null
                        : jsonEncode(initialPhotoAnalysis.possibleIssues),
                  ),
                  aiCareSuggestions: Value(
                    initialPhotoAnalysis == null
                        ? null
                        : jsonEncode(initialPhotoAnalysis.careSuggestions),
                  ),
                  aiModel: Value(initialPhotoAnalysis?.modelUsed),
                  analyzedAt: Value(
                    initialPhotoAnalysis == null ? null : nowMillis,
                  ),
                ),
              );
        }

        for (final task in initialTasks) {
          await _db
              .into(_db.careTasks)
              .insert(
                CareTasksCompanion.insert(
                  id: _uuid.v4(),
                  plantId: plantId,
                  title: task.title,
                  taskType: task.taskType.storageKey,
                  instructions: Value(task.instructions),
                  intervalDays: Value(task.intervalDays),
                  nextDueAt: Value(task.nextDueAt?.utcEpochMillis),
                  reminderEnabled: Value(task.reminderEnabled),
                  createdAt: nowMillis,
                  updatedAt: nowMillis,
                ),
              );
        }
      });

      return Plant(
        id: plantId,
        displayName: draft.displayName,
        speciesId: draft.speciesId,
        photoPath: draft.photoPath,
        location: resolvedLocation,
        notes: draft.notes,
        createdAt: now,
        updatedAt: now,
      );
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not save the plant.', cause: error);
    }
  }

  @override
  Future<Plant> updatePlant(
    String plantId,
    PlantDraft draft, {
    int newPhotoSizeBytes = 0,
    AiPlantAnalysis? newPhotoAnalysis,
  }) async {
    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;

    try {
      final existing = await getPlantById(plantId);
      if (existing == null) {
        throw const NotFoundError('Plant was not found.');
      }

      late final String resolvedLocation;
      await _db.transaction(() async {
        resolvedLocation =
            draft.location ??
            await _resolveUniqueLocation(excludePlantId: plantId);

        await (_db.update(
          _db.plants,
        )..where((t) => t.id.equals(plantId))).write(
          PlantsCompanion(
            displayName: Value(draft.displayName),
            speciesId: Value(draft.speciesId),
            photoPath: Value(draft.photoPath),
            location: Value(resolvedLocation),
            notes: Value(draft.notes),
            updatedAt: Value(nowMillis),
          ),
        );

        // If user added a brand-new photo during edit, record it in photo history
        // while preserving previous photos for timeline progress tracking.
        if (draft.photoPath != null && draft.photoPath != existing.photoPath) {
          await _db
              .into(_db.plantPhotos)
              .insert(
                PlantPhotosCompanion.insert(
                  id: _uuid.v4(),
                  plantId: plantId,
                  plantNameSnapshot: draft.displayName,
                  location: resolvedLocation,
                  photoPath: draft.photoPath!,
                  sizeBytes: Value(newPhotoSizeBytes),
                  capturedAt: nowMillis,
                  aiIdentifiedName: Value(newPhotoAnalysis?.identifiedName),
                  aiConfidence: Value(newPhotoAnalysis?.confidence.name),
                  aiHealthSummary: Value(newPhotoAnalysis?.healthSummary),
                  aiPossibleIssues: Value(
                    newPhotoAnalysis == null
                        ? null
                        : jsonEncode(newPhotoAnalysis.possibleIssues),
                  ),
                  aiCareSuggestions: Value(
                    newPhotoAnalysis == null
                        ? null
                        : jsonEncode(newPhotoAnalysis.careSuggestions),
                  ),
                  aiModel: Value(newPhotoAnalysis?.modelUsed),
                  analyzedAt: Value(
                    newPhotoAnalysis == null ? null : nowMillis,
                  ),
                ),
              );
        }
      });

      return Plant(
        id: plantId,
        displayName: draft.displayName,
        speciesId: draft.speciesId,
        photoPath: draft.photoPath,
        location: resolvedLocation,
        notes: draft.notes,
        createdAt: existing.createdAt,
        updatedAt: now,
      );
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not update the plant.', cause: error);
    }
  }

  @override
  Future<void> deletePlant(String plantId) async {
    final existing = await getPlantById(plantId);
    if (existing == null) {
      throw const NotFoundError('Plant was not found.');
    }

    final photoRows = await (_db.select(
      _db.plantPhotos,
    )..where((t) => t.plantId.equals(plantId))).get();
    final pathsToDelete = <String>{
      if (existing.photoPath != null) existing.photoPath!,
      for (final row in photoRows) row.photoPath,
    };

    try {
      final deletedRows = await _db.transaction(() async {
        return (_db.delete(
          _db.plants,
        )..where((t) => t.id.equals(plantId))).go();
      });
      if (deletedRows == 0) {
        throw const NotFoundError('Plant was not found.');
      }
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not delete the plant.', cause: error);
    }

    PhotoStorageError? lastPhotoError;
    for (final path in pathsToDelete) {
      try {
        await _photoStorage.deletePhoto(path);
      } on PhotoStorageError catch (error) {
        lastPhotoError = error;
      }
    }
    if (lastPhotoError != null) {
      throw lastPhotoError;
    }
  }
}

/// Drift-backed implementation of [PlantPhotoRepository].
final class DriftPlantPhotoRepository implements PlantPhotoRepository {
  DriftPlantPhotoRepository({
    required AppDatabase database,
    required this._photoStorage,
    Clock? clock,
    Uuid? uuid,
  }) : _db = database,
       _clock = clock ?? const SystemClock(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final PhotoStorage _photoStorage;
  final Clock _clock;
  final Uuid _uuid;

  PlantPhotoEntry _mapRow(PlantPhotoRow row) {
    return PlantPhotoEntry(
      id: row.id,
      plantId: row.plantId,
      plantNameSnapshot: row.plantNameSnapshot,
      location: row.location,
      photoPath: row.photoPath,
      sizeBytes: row.sizeBytes,
      capturedAt: DateTime.fromMillisecondsSinceEpoch(
        row.capturedAt,
        isUtc: true,
      ),
      isArchived: row.isArchived,
      archivedAt: row.archivedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.archivedAt!, isUtc: true),
      aiIdentifiedName: row.aiIdentifiedName,
      aiConfidence: row.aiConfidence == null
          ? null
          : AiConfidence.fromString(row.aiConfidence),
      aiHealthSummary: row.aiHealthSummary,
      aiPossibleIssues: _decodeStringList(row.aiPossibleIssues),
      aiCareSuggestions: _decodeStringList(row.aiCareSuggestions),
      aiModel: row.aiModel,
      analyzedAt: row.analyzedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.analyzedAt!, isUtc: true),
    );
  }

  List<String> _decodeStringList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
      }
    } catch (_) {
      // Fallback for plain newline-separated strings if present.
    }
    return const [];
  }

  @override
  Stream<List<PlantPhotoEntry>> observePhotosForPlant(String plantId) {
    final query = _db.select(_db.plantPhotos)
      ..where((t) => t.plantId.equals(plantId))
      ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]);
    return query.watch().map(
      (rows) => rows.map(_mapRow).toList(growable: false),
    );
  }

  @override
  Future<List<PlantPhotoEntry>> listPhotosForPlant(String plantId) async {
    try {
      final query = _db.select(_db.plantPhotos)
        ..where((t) => t.plantId.equals(plantId))
        ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]);
      final rows = await query.get();
      return rows.map(_mapRow).toList(growable: false);
    } catch (error) {
      throw DatabaseError('Could not load plant photo history.', cause: error);
    }
  }

  @override
  Future<StorageUsageSummary> getStorageUsage() async {
    try {
      final photos = await _db.select(_db.plantPhotos).get();
      final settingsRow = await (_db.select(
        _db.appSettingsTable,
      )..where((t) => t.id.equals(1))).getSingleOrNull();
      final limitMb =
          settingsRow?.storageLimitMb ?? AppSettings.defaultStorageLimitMb;

      var activeBytes = 0;
      var archivedBytes = 0;
      var activeCount = 0;
      var archivedCount = 0;
      for (final row in photos) {
        if (row.isArchived) {
          archivedBytes += row.sizeBytes;
          archivedCount++;
        } else {
          activeBytes += row.sizeBytes;
          activeCount++;
        }
      }
      return StorageUsageSummary(
        activeBytes: activeBytes,
        archivedBytes: archivedBytes,
        activePhotoCount: activeCount,
        archivedPhotoCount: archivedCount,
        limitMb: limitMb,
      );
    } catch (error) {
      throw DatabaseError(
        'Could not calculate photo storage usage.',
        cause: error,
      );
    }
  }

  @override
  Stream<StorageUsageSummary> observeStorageUsage() {
    return Stream.multi((controller) {
      Future<void> emit() async {
        try {
          final summary = await getStorageUsage();
          if (!controller.isClosed) controller.add(summary);
        } catch (error, stack) {
          if (!controller.isClosed) controller.addError(error, stack);
        }
      }

      final subs = <StreamSubscription<dynamic>>[
        _db.select(_db.plantPhotos).watch().listen((_) => emit()),
        _db.select(_db.appSettingsTable).watch().listen((_) => emit()),
      ];
      controller.onCancel = () async {
        for (final sub in subs) {
          await sub.cancel();
        }
      };
      emit();
    });
  }

  @override
  Future<PlantPhotoEntry> addPhotoToPlant({
    required String plantId,
    required String location,
    required String photoPath,
    required int sizeBytes,
    AiPlantAnalysis? analysis,
  }) async {
    final trimmedLocation = location.trim();
    if (trimmedLocation.isEmpty) {
      throw const ValidationError(
        'Location is required when adding a photo.',
        field: 'location',
      );
    }
    if (trimmedLocation.length > 80) {
      throw const ValidationError(
        'Location must be 80 characters or fewer.',
        field: 'location',
      );
    }

    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;
    final photoId = _uuid.v4();

    try {
      return await _db.transaction(() async {
        final plantRow = await (_db.select(
          _db.plants,
        )..where((t) => t.id.equals(plantId))).getSingleOrNull();
        if (plantRow == null) {
          throw const NotFoundError('Plant was not found.');
        }

        await _db
            .into(_db.plantPhotos)
            .insert(
              PlantPhotosCompanion.insert(
                id: photoId,
                plantId: plantId,
                plantNameSnapshot: plantRow.displayName,
                location: trimmedLocation,
                photoPath: photoPath,
                sizeBytes: Value(sizeBytes),
                capturedAt: nowMillis,
                aiIdentifiedName: Value(analysis?.identifiedName),
                aiConfidence: Value(analysis?.confidence.name),
                aiHealthSummary: Value(analysis?.healthSummary),
                aiPossibleIssues: Value(
                  analysis == null ? null : jsonEncode(analysis.possibleIssues),
                ),
                aiCareSuggestions: Value(
                  analysis == null
                      ? null
                      : jsonEncode(analysis.careSuggestions),
                ),
                aiModel: Value(analysis?.modelUsed),
                analyzedAt: Value(analysis == null ? null : nowMillis),
              ),
            );

        await (_db.update(
          _db.plants,
        )..where((t) => t.id.equals(plantId))).write(
          PlantsCompanion(
            photoPath: Value(photoPath),
            updatedAt: Value(nowMillis),
          ),
        );

        return PlantPhotoEntry(
          id: photoId,
          plantId: plantId,
          plantNameSnapshot: plantRow.displayName,
          location: trimmedLocation,
          photoPath: photoPath,
          sizeBytes: sizeBytes,
          capturedAt: now,
          isArchived: false,
          aiIdentifiedName: analysis?.identifiedName,
          aiConfidence: analysis?.confidence,
          aiHealthSummary: analysis?.healthSummary,
          aiPossibleIssues: analysis?.possibleIssues ?? const [],
          aiCareSuggestions: analysis?.careSuggestions ?? const [],
          aiModel: analysis?.modelUsed,
          analyzedAt: analysis == null ? null : now,
        );
      });
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError(
        'Could not save photo to plant history.',
        cause: error,
      );
    }
  }

  @override
  Future<PlantPhotoEntry> attachAnalysisToPhoto({
    required String photoId,
    required AiPlantAnalysis analysis,
  }) async {
    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;

    try {
      final row = await (_db.select(
        _db.plantPhotos,
      )..where((t) => t.id.equals(photoId))).getSingleOrNull();
      if (row == null) {
        throw const NotFoundError('Photo entry was not found.');
      }

      await (_db.update(
        _db.plantPhotos,
      )..where((t) => t.id.equals(photoId))).write(
        PlantPhotosCompanion(
          aiIdentifiedName: Value(analysis.identifiedName),
          aiConfidence: Value(analysis.confidence.name),
          aiHealthSummary: Value(analysis.healthSummary),
          aiPossibleIssues: Value(jsonEncode(analysis.possibleIssues)),
          aiCareSuggestions: Value(jsonEncode(analysis.careSuggestions)),
          aiModel: Value(analysis.modelUsed),
          analyzedAt: Value(nowMillis),
        ),
      );

      final updated = await (_db.select(
        _db.plantPhotos,
      )..where((t) => t.id.equals(photoId))).getSingle();
      return _mapRow(updated);
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not save AI progress on photo.', cause: error);
    }
  }

  Future<void> _refreshPlantCoverPhoto(String plantId) async {
    final latestActive =
        await (_db.select(_db.plantPhotos)
              ..where(
                (t) => t.plantId.equals(plantId) & t.isArchived.equals(false),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)])
              ..limit(1))
            .getSingleOrNull();

    await (_db.update(_db.plants)..where((t) => t.id.equals(plantId))).write(
      PlantsCompanion(
        photoPath: Value(latestActive?.photoPath),
        updatedAt: Value(_clock.nowUtc().utcEpochMillis),
      ),
    );
  }

  @override
  Future<PlantPhotoEntry> archivePhoto(String photoId) async {
    try {
      final row = await (_db.select(
        _db.plantPhotos,
      )..where((t) => t.id.equals(photoId))).getSingleOrNull();
      if (row == null) {
        throw const NotFoundError('Photo entry was not found.');
      }
      if (row.isArchived) return _mapRow(row);

      final archivedPath = await _photoStorage.archivePhoto(row.photoPath);
      final nowMillis = _clock.nowUtc().utcEpochMillis;

      await _db.transaction(() async {
        await (_db.update(
          _db.plantPhotos,
        )..where((t) => t.id.equals(photoId))).write(
          PlantPhotosCompanion(
            photoPath: Value(archivedPath),
            isArchived: const Value(true),
            archivedAt: Value(nowMillis),
          ),
        );
        await _refreshPlantCoverPhoto(row.plantId);
      });

      final updated = await (_db.select(
        _db.plantPhotos,
      )..where((t) => t.id.equals(photoId))).getSingle();
      return _mapRow(updated);
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not archive photo.', cause: error);
    }
  }

  @override
  Future<int> archiveOlderPhotos({int keepLatestPerPlant = 1}) async {
    try {
      final activeRows =
          await (_db.select(_db.plantPhotos)
                ..where((t) => t.isArchived.equals(false))
                ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]))
              .get();

      final countsByPlant = <String, int>{};
      final toArchive = <PlantPhotoRow>[];
      for (final row in activeRows) {
        final seen = countsByPlant[row.plantId] ?? 0;
        countsByPlant[row.plantId] = seen + 1;
        if (seen >= keepLatestPerPlant) {
          toArchive.add(row);
        }
      }

      var archivedCount = 0;
      for (final row in toArchive) {
        await archivePhoto(row.id);
        archivedCount++;
      }
      return archivedCount;
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not archive older photos.', cause: error);
    }
  }

  @override
  Future<void> clearPhoto(String photoId) async {
    try {
      final row = await (_db.select(
        _db.plantPhotos,
      )..where((t) => t.id.equals(photoId))).getSingleOrNull();
      if (row == null) {
        throw const NotFoundError('Photo entry was not found.');
      }

      await _db.transaction(() async {
        await (_db.delete(
          _db.plantPhotos,
        )..where((t) => t.id.equals(photoId))).go();
        await _refreshPlantCoverPhoto(row.plantId);
      });

      await _photoStorage.deletePhoto(row.photoPath);
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not delete photo.', cause: error);
    }
  }

  @override
  Future<int> clearArchivedPhotos() async {
    try {
      final archived = await (_db.select(
        _db.plantPhotos,
      )..where((t) => t.isArchived.equals(true))).get();
      if (archived.isEmpty) return 0;

      await _db.transaction(() async {
        await (_db.delete(
          _db.plantPhotos,
        )..where((t) => t.isArchived.equals(true))).go();
      });

      for (final row in archived) {
        await _photoStorage.deletePhoto(row.photoPath);
      }
      return archived.length;
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not clear archived photos.', cause: error);
    }
  }

  @override
  Future<int> clearOlderActivePhotos({int keepLatestPerPlant = 1}) async {
    try {
      final activeRows =
          await (_db.select(_db.plantPhotos)
                ..where((t) => t.isArchived.equals(false))
                ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]))
              .get();

      final countsByPlant = <String, int>{};
      final toDelete = <PlantPhotoRow>[];
      for (final row in activeRows) {
        final seen = countsByPlant[row.plantId] ?? 0;
        countsByPlant[row.plantId] = seen + 1;
        if (seen >= keepLatestPerPlant) {
          toDelete.add(row);
        }
      }

      for (final row in toDelete) {
        await clearPhoto(row.id);
      }
      return toDelete.length;
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not clear older photos.', cause: error);
    }
  }
}
