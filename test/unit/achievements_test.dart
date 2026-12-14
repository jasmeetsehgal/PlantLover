import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/storage/photo_storage.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/achievements/data/drift_achievement_service.dart';
import 'package:plant_lover/features/achievements/domain/achievement.dart';
import 'package:plant_lover/features/care/data/drift_care_task_repository.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/data/drift_plant_repository.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';

void main() {
  group('DriftAchievementService', () {
    late Directory tempDir;
    late AppDatabase db;
    late FixedClock clock;
    late DriftPlantRepository plantRepo;
    late DriftCareTaskRepository taskRepo;
    late DriftAchievementService achievements;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('plantlover_ach_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      clock = FixedClock(DateTime.utc(2026, 6, 1, 9));
      plantRepo = DriftPlantRepository(
        database: db,
        photoStorage: AppPrivatePhotoStorage(
          rootDirectoryProvider: () async => tempDir,
        ),
        clock: clock,
      );
      taskRepo = DriftCareTaskRepository(database: db, clock: clock);
      achievements = DriftAchievementService(database: db, clock: clock);
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'unlocks all 5 achievements at exact thresholds and stays idempotent',
      () async {
        // Below all thresholds
        expect(await achievements.evaluateAndUnlock(), isEmpty);

        // 1st plant without photo -> unlocks first_plant only
        final p1 = await plantRepo.createPlant(
          PlantDraft.validated(displayName: 'Plant 1'),
        );
        final firstUnlock = await achievements.evaluateAndUnlock();
        expect(firstUnlock.map((a) => a.id), [AchievementIds.firstPlant]);

        // Re-evaluating does not re-unlock
        expect(await achievements.evaluateAndUnlock(), isEmpty);

        // Add 3 more plants (4 total -> still below 5)
        for (var i = 2; i <= 4; i++) {
          await plantRepo.createPlant(
            PlantDraft.validated(displayName: 'Plant $i'),
          );
        }
        expect(await achievements.evaluateAndUnlock(), isEmpty);

        // Check progress reports 4 / 5 for plant_collector_5
        var statuses = await achievements.listAchievements();
        final collectorBelow = statuses.firstWhere(
          (s) => s.definition.id == AchievementIds.plantCollector5,
        );
        expect(collectorBelow.isUnlocked, isFalse);
        expect(collectorBelow.clampedProgress, 4);

        // 5th plant WITH photo -> unlocks plant_collector_5 and photo_added
        await plantRepo.createPlant(
          PlantDraft.validated(
            displayName: 'Plant 5',
            photoPath: 'plant_photos/fake.jpg',
          ),
        );
        final fifthUnlock = await achievements.evaluateAndUnlock();
        expect(
          fifthUnlock.map((a) => a.id),
          unorderedEquals([
            AchievementIds.plantCollector5,
            AchievementIds.photoAdded,
          ]),
        );

        // Create task and complete 1 -> unlocks first_care
        final task = await taskRepo.createTask(
          CareTaskDraft.validated(
            plantId: p1.id,
            title: 'Water',
            taskType: CareTaskType.watering,
            intervalDays: 5,
            nextDueAt: clock.nowUtc(),
          ),
        );
        await taskRepo.completeTask(taskId: task.id);
        final firstCareUnlock = await achievements.evaluateAndUnlock();
        expect(firstCareUnlock.map((a) => a.id), [AchievementIds.firstCare]);

        // Complete 8 more (total 9 -> just below 10)
        for (var i = 0; i < 8; i++) {
          clock.advance(const Duration(days: 1));
          await taskRepo.completeTask(taskId: task.id);
        }
        expect(await achievements.evaluateAndUnlock(), isEmpty);

        statuses = await achievements.listAchievements();
        final carerBelow = statuses.firstWhere(
          (s) => s.definition.id == AchievementIds.careTasks10,
        );
        expect(carerBelow.isUnlocked, isFalse);
        expect(carerBelow.clampedProgress, 9);

        // 10th completion -> unlocks care_tasks_10
        clock.advance(const Duration(days: 1));
        await taskRepo.completeTask(taskId: task.id);
        final tenthUnlock = await achievements.evaluateAndUnlock();
        expect(tenthUnlock.map((a) => a.id), [AchievementIds.careTasks10]);

        // Above thresholds (11th completion) -> nothing newly unlocked
        clock.advance(const Duration(days: 1));
        await taskRepo.completeTask(taskId: task.id);
        expect(await achievements.evaluateAndUnlock(), isEmpty);
      },
    );
  });
}
