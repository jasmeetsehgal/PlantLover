/// Stable IDs for v1 achievements as defined in PLAN.md.
abstract final class AchievementIds {
  static const String firstPlant = 'first_plant';
  static const String plantCollector5 = 'plant_collector_5';
  static const String firstCare = 'first_care';
  static const String careTasks10 = 'care_tasks_10';
  static const String photoAdded = 'photo_added';
}

/// Metrics derived from persisted plant and care-completion records.
final class AchievementMetrics {
  const AchievementMetrics({
    required this.plantCount,
    required this.plantsWithPhotoCount,
    required this.completionCount,
  });

  final int plantCount;
  final int plantsWithPhotoCount;
  final int completionCount;
}

/// Code-defined achievement catalogue entry.
final class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.targetCount,
    required this.currentCount,
  });

  final String id;
  final String title;
  final String description;
  final String iconKey;
  final int targetCount;
  final int Function(AchievementMetrics metrics) currentCount;

  bool isSatisfiedBy(AchievementMetrics metrics) =>
      currentCount(metrics) >= targetCount;
}

/// Authoritative v1 achievement catalogue.
final List<AchievementDefinition> achievementCatalogue = [
  AchievementDefinition(
    id: AchievementIds.firstPlant,
    title: 'First plant',
    description: 'Save the first plant',
    iconKey: 'sprout',
    targetCount: 1,
    currentCount: (m) => m.plantCount,
  ),
  AchievementDefinition(
    id: AchievementIds.plantCollector5,
    title: 'Growing collection',
    description: 'Have 5 plants at the same time',
    iconKey: 'collection',
    targetCount: 5,
    currentCount: (m) => m.plantCount,
  ),
  AchievementDefinition(
    id: AchievementIds.firstCare,
    title: 'A little care goes a long way',
    description: 'Complete the first care task',
    iconKey: 'water_drop',
    targetCount: 1,
    currentCount: (m) => m.completionCount,
  ),
  AchievementDefinition(
    id: AchievementIds.careTasks10,
    title: 'Consistent carer',
    description: 'Complete 10 care tasks total',
    iconKey: 'sparkle',
    targetCount: 10,
    currentCount: (m) => m.completionCount,
  ),
  AchievementDefinition(
    id: AchievementIds.photoAdded,
    title: 'Picture perfect',
    description: 'Save a plant with a photo',
    iconKey: 'photo',
    targetCount: 1,
    currentCount: (m) => m.plantsWithPhotoCount,
  ),
];

/// Combined UI/domain view of an achievement with unlock state and progress.
final class AchievementStatus {
  const AchievementStatus({
    required this.definition,
    required this.unlockedAt,
    required this.currentProgress,
  });

  final AchievementDefinition definition;
  final DateTime? unlockedAt;
  final int currentProgress;

  bool get isUnlocked => unlockedAt != null;

  int get clampedProgress {
    if (isUnlocked) return definition.targetCount;
    if (currentProgress < 0) return 0;
    if (currentProgress > definition.targetCount) {
      return definition.targetCount;
    }
    return currentProgress;
  }
}

/// Service evaluating and persisting achievements idempotently.
abstract interface class AchievementService {
  /// Evaluates all predicates against current persisted data and unlocks any
  /// newly satisfied achievements. Returns only the newly unlocked items.
  Future<List<AchievementDefinition>> evaluateAndUnlock();

  Stream<List<AchievementStatus>> observeAchievements();

  Future<List<AchievementStatus>> listAchievements();
}
