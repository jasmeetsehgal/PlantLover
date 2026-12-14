import 'package:plant_lover/features/care/domain/care_task_type.dart';

/// Default care task template bundled with a species entry.
final class CareTaskTemplate {
  const CareTaskTemplate({
    required this.taskType,
    required this.title,
    required this.instructions,
    this.intervalDays,
  });

  final CareTaskType taskType;
  final String title;
  final String instructions;
  final int? intervalDays;
}

/// Bundled, read-only plant species entry and general care guidance.
final class Species {
  const Species({
    required this.id,
    required this.commonName,
    this.scientificName,
    required this.aliases,
    required this.shortDescription,
    required this.lightGuidance,
    required this.wateringGuidance,
    required this.feedingGuidance,
    required this.defaultTasks,
  });

  final String id;
  final String commonName;
  final String? scientificName;
  final List<String> aliases;
  final String shortDescription;
  final String lightGuidance;
  final String wateringGuidance;
  final String feedingGuidance;
  final List<CareTaskTemplate> defaultTasks;

  /// Case-insensitive match across common name, scientific name, and aliases.
  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    if (commonName.toLowerCase().contains(normalized)) return true;
    if (scientificName != null &&
        scientificName!.toLowerCase().contains(normalized)) {
      return true;
    }
    for (final alias in aliases) {
      if (alias.toLowerCase().contains(normalized)) return true;
    }
    return false;
  }
}

/// Replaceable species knowledge and care-guidance contract.
///
/// V1 implementation is strictly offline and deterministic; it never performs
/// automated image identification or disease diagnosis.
abstract interface class DiagnosisService {
  Future<List<Species>> listAllSpecies();

  Future<List<Species>> searchSpecies(String query);

  Future<Species?> getSpeciesById(String speciesId);
}
