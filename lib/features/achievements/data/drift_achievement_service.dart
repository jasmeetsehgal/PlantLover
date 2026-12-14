import 'dart:async';

import 'package:drift/drift.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/achievements/domain/achievement.dart';

/// Drift-backed idempotent [AchievementService].
final class DriftAchievementService implements AchievementService {
  DriftAchievementService({required AppDatabase database, Clock? clock})
    : _db = database,
      _clock = clock ?? const SystemClock();

  final AppDatabase _db;
  final Clock _clock;

  Future<AchievementMetrics> _loadMetrics() async {
    final plantCountExpr = _db.plants.id.count();
    final plantCountRow = await (_db.selectOnly(
      _db.plants,
    )..addColumns([plantCountExpr])).getSingle();

    final photoCountExpr = _db.plants.id.count();
    final photoCountRow =
        await (_db.selectOnly(_db.plants)
              ..addColumns([photoCountExpr])
              ..where(_db.plants.photoPath.isNotNull()))
            .getSingle();

    final completionCountExpr = _db.careCompletions.id.count();
    final completionCountRow = await (_db.selectOnly(
      _db.careCompletions,
    )..addColumns([completionCountExpr])).getSingle();

    return AchievementMetrics(
      plantCount: plantCountRow.read(plantCountExpr) ?? 0,
      plantsWithPhotoCount: photoCountRow.read(photoCountExpr) ?? 0,
      completionCount: completionCountRow.read(completionCountExpr) ?? 0,
    );
  }

  @override
  Future<List<AchievementDefinition>> evaluateAndUnlock() async {
    try {
      final nowMillis = _clock.nowUtc().utcEpochMillis;
      return await _db.transaction(() async {
        final metrics = await _loadMetrics();
        final existingRows = await _db.select(_db.unlockedAchievements).get();
        final alreadyUnlocked = {
          for (final row in existingRows) row.achievementId,
        };

        final newlyUnlocked = <AchievementDefinition>[];
        for (final definition in achievementCatalogue) {
          if (alreadyUnlocked.contains(definition.id)) continue;
          if (!definition.isSatisfiedBy(metrics)) continue;

          await _db
              .into(_db.unlockedAchievements)
              .insert(
                UnlockedAchievementsCompanion.insert(
                  achievementId: definition.id,
                  unlockedAt: nowMillis,
                ),
                mode: InsertMode.insertOrIgnore,
              );
          newlyUnlocked.add(definition);
        }
        return List.unmodifiable(newlyUnlocked);
      });
    } catch (error) {
      throw DatabaseError(
        'Could not evaluate local achievements.',
        cause: error,
      );
    }
  }

  List<AchievementStatus> _combineStatuses({
    required Map<String, DateTime> unlockedById,
    required AchievementMetrics metrics,
  }) {
    return achievementCatalogue
        .map(
          (def) => AchievementStatus(
            definition: def,
            unlockedAt: unlockedById[def.id],
            currentProgress: def.currentCount(metrics),
          ),
        )
        .toList(growable: false);
  }

  @override
  Stream<List<AchievementStatus>> observeAchievements() {
    return Stream.multi((controller) {
      Future<void> emitLatest() async {
        try {
          final statuses = await listAchievements();
          if (!controller.isClosed) {
            controller.add(statuses);
          }
        } catch (error, stack) {
          if (!controller.isClosed) {
            controller.addError(error, stack);
          }
        }
      }

      final subs = <StreamSubscription<dynamic>>[
        _db
            .select(_db.unlockedAchievements)
            .watch()
            .listen((_) => emitLatest()),
        _db.select(_db.plants).watch().listen((_) => emitLatest()),
        _db.select(_db.careCompletions).watch().listen((_) => emitLatest()),
      ];

      controller.onCancel = () async {
        for (final sub in subs) {
          await sub.cancel();
        }
      };

      emitLatest();
    });
  }

  @override
  Future<List<AchievementStatus>> listAchievements() async {
    try {
      final metrics = await _loadMetrics();
      final rows = await _db.select(_db.unlockedAchievements).get();
      final unlockedById = {
        for (final row in rows)
          row.achievementId: DateTime.fromMillisecondsSinceEpoch(
            row.unlockedAt,
            isUtc: true,
          ),
      };
      return _combineStatuses(unlockedById: unlockedById, metrics: metrics);
    } catch (error) {
      throw DatabaseError('Could not load achievements.', cause: error);
    }
  }
}
