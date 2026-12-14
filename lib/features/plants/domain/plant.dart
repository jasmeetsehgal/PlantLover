import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';

/// Household plant catalogued by the user with a mandatory unique/explicit location.
final class Plant {
  const Plant({
    required this.id,
    required this.displayName,
    this.speciesId,
    this.photoPath,
    required this.location,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final String? speciesId;
  final String? photoPath;
  final String location;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Generates the next unused sequential location label (`Location 01`, `Location 02`, ...).
String generateUniqueDefaultLocation(Iterable<String> existingLocations) {
  final used = {
    for (final loc in existingLocations)
      if (loc.trim().isNotEmpty) loc.trim().toLowerCase(),
  };
  var index = 1;
  while (true) {
    final candidate = 'Location ${index.toString().padLeft(2, '0')}';
    if (!used.contains(candidate.toLowerCase())) {
      return candidate;
    }
    index++;
  }
}

/// Validated plant input at the domain boundary.
///
/// When [location] is omitted or blank, the repository assigns the next unique
/// sequential default (`Location 01..n`) transactionally.
final class PlantDraft {
  PlantDraft._({
    required this.displayName,
    required this.speciesId,
    required this.photoPath,
    required this.location,
    required this.notes,
  });

  factory PlantDraft.validated({
    required String displayName,
    String? speciesId,
    String? photoPath,
    String? location,
    String? notes,
  }) {
    final trimmedName = displayName.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationError(
        'Plant name is required.',
        field: 'displayName',
      );
    }
    if (trimmedName.length > 60) {
      throw const ValidationError(
        'Plant name must be 60 characters or fewer.',
        field: 'displayName',
      );
    }

    final normalizedLocation = _normalizeOptional(location);
    if (normalizedLocation != null && normalizedLocation.length > 80) {
      throw const ValidationError(
        'Location must be 80 characters or fewer.',
        field: 'location',
      );
    }

    final normalizedNotes = _normalizeOptional(notes);
    if (normalizedNotes != null && normalizedNotes.length > 1000) {
      throw const ValidationError(
        'Notes must be 1000 characters or fewer.',
        field: 'notes',
      );
    }

    return PlantDraft._(
      displayName: trimmedName,
      speciesId: _normalizeOptional(speciesId),
      photoPath: _normalizeOptional(photoPath),
      location: normalizedLocation,
      notes: normalizedNotes,
    );
  }

  final String displayName;
  final String? speciesId;
  final String? photoPath;
  final String? location;
  final String? notes;
}

String? _normalizeOptional(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Persistence contract for plants and transactional plant-with-tasks creation.
abstract interface class PlantRepository {
  Stream<List<Plant>> observeAllPlants();

  Future<List<Plant>> listAllPlants();

  Future<Plant?> getPlantById(String plantId);

  Stream<Plant?> observePlantById(String plantId);

  /// Creates a plant, optional initial photo entry, and optional default care
  /// tasks in a single transaction.
  Future<Plant> createPlant(
    PlantDraft draft, {
    List<CareTaskDraft> initialTasks = const [],
    int initialPhotoSizeBytes = 0,
    AiPlantAnalysis? initialPhotoAnalysis,
  });

  Future<Plant> updatePlant(
    String plantId,
    PlantDraft draft, {
    int newPhotoSizeBytes = 0,
    AiPlantAnalysis? newPhotoAnalysis,
  });

  /// Deletes the plant, cascading its tasks, completions, and photo records,
  /// and cleans up all owned photo files if present.
  Future<void> deletePlant(String plantId);
}

/// Persistence contract for multi-photo plant history, AI progress, and quota management.
abstract interface class PlantPhotoRepository {
  Stream<List<PlantPhotoEntry>> observePhotosForPlant(String plantId);

  Future<List<PlantPhotoEntry>> listPhotosForPlant(String plantId);

  Stream<StorageUsageSummary> observeStorageUsage();

  Future<StorageUsageSummary> getStorageUsage();

  /// Adds a new photo entry to a plant at [location], updating the plant's
  /// latest cover photo in the same transaction.
  Future<PlantPhotoEntry> addPhotoToPlant({
    required String plantId,
    required String location,
    required String photoPath,
    required int sizeBytes,
    AiPlantAnalysis? analysis,
  });

  /// Saves or updates AI analysis results on an existing photo history entry.
  Future<PlantPhotoEntry> attachAnalysisToPhoto({
    required String photoId,
    required AiPlantAnalysis analysis,
  });

  /// Archives a specific photo to archive storage while preserving text history.
  Future<PlantPhotoEntry> archivePhoto(String photoId);

  /// Archives older active photos, keeping up to [keepLatestPerPlant] active per plant.
  Future<int> archiveOlderPhotos({int keepLatestPerPlant = 1});

  /// Permanently deletes a single photo record and its underlying file.
  Future<void> clearPhoto(String photoId);

  /// Permanently deletes all archived photo records and their underlying files.
  Future<int> clearArchivedPhotos();

  /// Permanently deletes older active photos beyond [keepLatestPerPlant] per plant.
  Future<int> clearOlderActivePhotos({int keepLatestPerPlant = 1});
}
