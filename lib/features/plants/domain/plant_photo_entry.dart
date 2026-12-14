import 'package:plant_lover/features/ai/domain/ai_config.dart';

/// A timestamped photo entry for a plant, tagged with plant name, location,
/// file size, archive state, and optional AI health analysis.
final class PlantPhotoEntry {
  const PlantPhotoEntry({
    required this.id,
    required this.plantId,
    required this.plantNameSnapshot,
    required this.location,
    required this.photoPath,
    required this.sizeBytes,
    required this.capturedAt,
    required this.isArchived,
    this.archivedAt,
    this.aiIdentifiedName,
    this.aiConfidence,
    this.aiHealthSummary,
    this.aiPossibleIssues = const [],
    this.aiCareSuggestions = const [],
    this.aiModel,
    this.analyzedAt,
  });

  final String id;
  final String plantId;
  final String plantNameSnapshot;
  final String location;
  final String photoPath;
  final int sizeBytes;
  final DateTime capturedAt;
  final bool isArchived;
  final DateTime? archivedAt;
  final String? aiIdentifiedName;
  final AiConfidence? aiConfidence;
  final String? aiHealthSummary;
  final List<String> aiPossibleIssues;
  final List<String> aiCareSuggestions;
  final String? aiModel;
  final DateTime? analyzedAt;

  bool get hasAnalysis => aiHealthSummary != null && analyzedAt != null;

  AiPlantAnalysis? toAiPlantAnalysis() {
    if (!hasAnalysis) return null;
    return AiPlantAnalysis(
      identifiedName: aiIdentifiedName ?? plantNameSnapshot,
      confidence: aiConfidence ?? AiConfidence.low,
      healthSummary: aiHealthSummary!,
      possibleIssues: aiPossibleIssues,
      careSuggestions: aiCareSuggestions,
      modelUsed: aiModel ?? 'AI',
    );
  }
}

/// Side-by-side progress summary comparing an earlier and newer analyzed photo.
final class PhotoProgressComparison {
  const PhotoProgressComparison({
    required this.location,
    required this.earlier,
    required this.latest,
    required this.daysElapsed,
    required this.resolvedIssues,
    required this.persistingIssues,
    required this.newIssues,
  });

  final String location;
  final PlantPhotoEntry earlier;
  final PlantPhotoEntry latest;
  final int daysElapsed;
  final List<String> resolvedIssues;
  final List<String> persistingIssues;
  final List<String> newIssues;

  String get timeframeLabel {
    if (daysElapsed <= 0) return 'Same day';
    if (daysElapsed == 1) return '1 day apart';
    return '$daysElapsed days apart';
  }
}

/// Builds a progress comparison from analyzed photos (newest-first list).
///
/// When [locationFilter] is provided, compares photos taken at that location
/// (case-insensitive); otherwise compares across the plant's analyzed timeline
/// (comparing the most recent check against the previous check, or earliest vs
/// latest when [compareWithEarliest] is true).
PhotoProgressComparison? buildPhotoProgressComparison(
  List<PlantPhotoEntry> entries, {
  String? locationFilter,
  bool compareWithEarliest = false,
}) {
  final analyzed = entries
      .where((e) {
        if (!e.hasAnalysis) return false;
        if (locationFilter == null || locationFilter.trim().isEmpty) {
          return true;
        }
        return e.location.trim().toLowerCase() ==
            locationFilter.trim().toLowerCase();
      })
      .toList(growable: false);

  if (analyzed.length < 2) return null;

  // Sort chronological ascending so earlier -> latest is deterministic.
  analyzed.sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
  final latest = analyzed.last;
  final earlier = compareWithEarliest
      ? analyzed.first
      : analyzed[analyzed.length - 2];

  final earlierDate = earlier.capturedAt.toLocal();
  final latestDate = latest.capturedAt.toLocal();
  final earlierDay = DateTime(
    earlierDate.year,
    earlierDate.month,
    earlierDate.day,
  );
  final latestDay = DateTime(latestDate.year, latestDate.month, latestDate.day);
  final daysElapsed = latestDay.difference(earlierDay).inDays;

  final earlierNorm = {
    for (final i in earlier.aiPossibleIssues) i.trim().toLowerCase(): i.trim(),
  };
  final latestNorm = {
    for (final i in latest.aiPossibleIssues) i.trim().toLowerCase(): i.trim(),
  };

  final resolved = <String>[
    for (final entry in earlierNorm.entries)
      if (!latestNorm.containsKey(entry.key)) entry.value,
  ];
  final persisting = <String>[
    for (final entry in latestNorm.entries)
      if (earlierNorm.containsKey(entry.key)) entry.value,
  ];
  final added = <String>[
    for (final entry in latestNorm.entries)
      if (!earlierNorm.containsKey(entry.key)) entry.value,
  ];

  final sameLocation =
      earlier.location.trim().toLowerCase() ==
      latest.location.trim().toLowerCase();
  final locationLabel = sameLocation
      ? latest.location
      : '${earlier.location} → ${latest.location}';

  return PhotoProgressComparison(
    location: locationLabel,
    earlier: earlier,
    latest: latest,
    daysElapsed: daysElapsed < 0 ? 0 : daysElapsed,
    resolvedIssues: List.unmodifiable(resolved),
    persistingIssues: List.unmodifiable(persisting),
    newIssues: List.unmodifiable(added),
  );
}

/// Live photo storage metrics against the user's configured MB limit.
final class StorageUsageSummary {
  const StorageUsageSummary({
    required this.activeBytes,
    required this.archivedBytes,
    required this.activePhotoCount,
    required this.archivedPhotoCount,
    required this.limitMb,
  });

  final int activeBytes;
  final int archivedBytes;
  final int activePhotoCount;
  final int archivedPhotoCount;
  final int limitMb;

  int get limitBytes => limitMb * 1024 * 1024;
  int get totalBytes => activeBytes + archivedBytes;
  bool get isAtOrOverLimit => activeBytes >= limitBytes;

  double get usageFraction {
    if (limitBytes <= 0) return 1.0;
    final ratio = activeBytes / limitBytes;
    if (ratio < 0) return 0;
    if (ratio > 1) return 1;
    return ratio;
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(2)} GB';
  }
}
