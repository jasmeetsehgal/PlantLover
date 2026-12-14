import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/care/domain/care_task_type.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';

/// Deterministic, offline [DiagnosisService] backed by the bundled JSON asset.
final class BundledSpeciesRepository implements DiagnosisService {
  BundledSpeciesRepository({
    AssetBundle? assetBundle,
    this.assetPath = 'assets/species.json',
  }) : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;
  final String assetPath;

  List<Species>? _cache;

  /// Parses and validates species JSON content. Exposed for unit testing.
  static List<Species> parseSpeciesJson(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (error) {
      throw ContentError(
        'Bundled plant catalogue JSON could not be parsed.',
        cause: error,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ContentError('Bundled plant catalogue has invalid format.');
    }

    final version = decoded['version'];
    if (version is! int || version < 1) {
      throw const ContentError('Bundled plant catalogue version is invalid.');
    }

    final rawList = decoded['species'];
    if (rawList is! List || rawList.isEmpty) {
      throw const ContentError(
        'Bundled plant catalogue contains no species entries.',
      );
    }

    final species = <Species>[];
    final seenIds = <String>{};

    for (final entry in rawList) {
      if (entry is! Map<String, dynamic>) {
        throw const ContentError('Species entry has invalid structure.');
      }
      final id = _requireNonEmptyString(entry, 'id');
      if (!seenIds.add(id)) {
        throw ContentError('Duplicate species ID "$id" in catalogue.');
      }
      final commonName = _requireNonEmptyString(entry, 'common_name');
      final scientificName = _optionalString(entry, 'scientific_name');
      final aliases = _stringList(entry, 'aliases');
      final shortDescription = _requireNonEmptyString(
        entry,
        'short_description',
      );
      final lightGuidance = _requireNonEmptyString(entry, 'light_guidance');
      final wateringGuidance = _requireNonEmptyString(
        entry,
        'watering_guidance',
      );
      final feedingGuidance = _requireNonEmptyString(entry, 'feeding_guidance');
      final templates = _parseTemplates(entry['default_tasks']);

      species.add(
        Species(
          id: id,
          commonName: commonName,
          scientificName: scientificName,
          aliases: aliases,
          shortDescription: shortDescription,
          lightGuidance: lightGuidance,
          wateringGuidance: wateringGuidance,
          feedingGuidance: feedingGuidance,
          defaultTasks: templates,
        ),
      );
    }

    species.sort(
      (a, b) =>
          a.commonName.toLowerCase().compareTo(b.commonName.toLowerCase()),
    );
    return List.unmodifiable(species);
  }

  static String _requireNonEmptyString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw ContentError('Species entry is missing required field "$key".');
    }
    return value.trim();
  }

  static String? _optionalString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is! String) {
      throw ContentError('Species field "$key" must be a string.');
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String> _stringList(Map<String, dynamic> map, String key) {
    final raw = map[key];
    if (raw == null) return const [];
    if (raw is! List) {
      throw ContentError('Species field "$key" must be a list.');
    }
    return raw
        .map((item) {
          if (item is! String || item.trim().isEmpty) {
            throw ContentError('Invalid alias in "$key".');
          }
          return item.trim();
        })
        .toList(growable: false);
  }

  static List<CareTaskTemplate> _parseTemplates(Object? rawTasks) {
    if (rawTasks == null) return const [];
    if (rawTasks is! List) {
      throw const ContentError('Species "default_tasks" must be a list.');
    }
    final templates = <CareTaskTemplate>[];
    for (final raw in rawTasks) {
      if (raw is! Map<String, dynamic>) {
        throw const ContentError('Task template has invalid structure.');
      }
      final typeKey = _requireNonEmptyString(raw, 'task_type');
      final CareTaskType taskType;
      try {
        taskType = CareTaskType.fromStorageKey(typeKey);
      } on ArgumentError catch (error) {
        throw ContentError(
          'Unknown care task type "$typeKey" in species template.',
          cause: error,
        );
      }
      final title = _requireNonEmptyString(raw, 'title');
      final instructions = _requireNonEmptyString(raw, 'instructions');
      final rawInterval = raw['interval_days'];
      int? intervalDays;
      if (rawInterval != null) {
        if (rawInterval is! int || rawInterval <= 0) {
          throw const ContentError(
            'Template "interval_days" must be a positive integer.',
          );
        }
        intervalDays = rawInterval;
      }
      templates.add(
        CareTaskTemplate(
          taskType: taskType,
          title: title,
          instructions: instructions,
          intervalDays: intervalDays,
        ),
      );
    }
    return List.unmodifiable(templates);
  }

  Future<List<Species>> _loadCatalogue() async {
    final cached = _cache;
    if (cached != null) return cached;

    final String rawJson;
    try {
      rawJson = await _assetBundle.loadString(assetPath);
    } catch (error) {
      throw ContentError(
        'Could not load the bundled plant species catalogue.',
        cause: error,
      );
    }
    final parsed = parseSpeciesJson(rawJson);
    _cache = parsed;
    return parsed;
  }

  @override
  Future<List<Species>> listAllSpecies() => _loadCatalogue();

  @override
  Future<List<Species>> searchSpecies(String query) async {
    final all = await _loadCatalogue();
    final trimmed = query.trim();
    if (trimmed.isEmpty) return all;
    return all.where((s) => s.matchesQuery(trimmed)).toList(growable: false);
  }

  @override
  Future<Species?> getSpeciesById(String speciesId) async {
    final all = await _loadCatalogue();
    for (final species in all) {
      if (species.id == speciesId) return species;
    }
    return null;
  }
}
