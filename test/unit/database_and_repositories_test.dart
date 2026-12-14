import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/storage/photo_storage.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/care/data/drift_care_task_repository.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/data/drift_plant_repository.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';
import 'package:plant_lover/features/settings/data/drift_settings_repository.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class _FailingDeletePhotoStorage implements PhotoStorage {
  _FailingDeletePhotoStorage(this._delegate);

  final PhotoStorage _delegate;
  bool failDelete = false;

  @override
  Future<void> deletePhoto(String relativePath) async {
    if (failDelete) {
      throw const PhotoStorageError('Simulated disk delete error.');
    }
    return _delegate.deletePhoto(relativePath);
  }

  @override
  Future<String> importPhoto(String sourceFilePath) =>
      _delegate.importPhoto(sourceFilePath);

  @override
  Future<int> measureSourceFileBytes(String sourceFilePath) =>
      _delegate.measureSourceFileBytes(sourceFilePath);

  @override
  Future<int> getPhotoSizeBytes(String relativePath) =>
      _delegate.getPhotoSizeBytes(relativePath);

  @override
  Future<String> archivePhoto(String relativePath) =>
      _delegate.archivePhoto(relativePath);

  @override
  Future<File?> resolvePhotoFile(String? relativePath) =>
      _delegate.resolvePhotoFile(relativePath);
}

void main() {
  group('AppDatabase migrations & repositories', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('plantlover_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('migrates v1 database to v2 preserving existing plants, tasks, and completions', () async {
      final dbFile = File(p.join(tempDir.path, 'migration.sqlite'));
      // Create v1 database directly with user_version = 1
      final raw = sql.sqlite3.open(dbFile.path);
      raw.execute('''
        CREATE TABLE plants (
          id TEXT NOT NULL PRIMARY KEY,
          display_name TEXT NOT NULL,
          species_id TEXT,
          photo_path TEXT,
          location TEXT,
          notes TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );
        CREATE TABLE care_tasks (
          id TEXT NOT NULL PRIMARY KEY,
          plant_id TEXT NOT NULL REFERENCES plants(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          task_type TEXT NOT NULL,
          instructions TEXT,
          interval_days INTEGER,
          next_due_at INTEGER,
          reminder_enabled INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        );
        CREATE TABLE care_completions (
          id TEXT NOT NULL PRIMARY KEY,
          task_id TEXT NOT NULL REFERENCES care_tasks(id) ON DELETE CASCADE,
          completed_at INTEGER NOT NULL,
          note TEXT
        );
        CREATE TABLE unlocked_achievements (
          achievement_id TEXT NOT NULL PRIMARY KEY,
          unlocked_at INTEGER NOT NULL
        );
        INSERT INTO plants VALUES ('p1', 'Fern', 'boston_fern', NULL, 'Bath', 'Likes mist', 1000, 1000);
        INSERT INTO care_tasks VALUES ('t1', 'p1', 'Water', 'watering', NULL, 4, 2000, 0, 1000, 1000);
        INSERT INTO care_completions VALUES ('c1', 't1', 1500, 'Damp');
        INSERT INTO unlocked_achievements VALUES ('first_plant', 1000);
        PRAGMA user_version = 1;
      ''');
      raw.close();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);

      final plants = await db.select(db.plants).get();
      final tasks = await db.select(db.careTasks).get();
      final completions = await db.select(db.careCompletions).get();
      final achievements = await db.select(db.unlockedAchievements).get();

      expect(plants.single.displayName, 'Fern');
      expect(tasks.single.title, 'Water');
      expect(completions.single.note, 'Damp');
      expect(achievements.single.achievementId, 'first_plant');

      // New v2/v3 tables app_settings and plant_photos are present.
      final settingsRows = await db.select(db.appSettingsTable).get();
      expect(settingsRows, isEmpty);
      final photoRows = await db.select(db.plantPhotos).get();
      expect(photoRows, isEmpty);
    });

    test('migrates v2 database to v3 backfilling missing locations, plant_photos, and 500MB limit', () async {
      final dbFile = File(p.join(tempDir.path, 'migration_v2.sqlite'));
      final raw = sql.sqlite3.open(dbFile.path);
      raw.execute('''
          CREATE TABLE plants (
            id TEXT NOT NULL PRIMARY KEY,
            display_name TEXT NOT NULL,
            species_id TEXT,
            photo_path TEXT,
            location TEXT,
            notes TEXT,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE TABLE care_tasks (
            id TEXT NOT NULL PRIMARY KEY,
            plant_id TEXT NOT NULL REFERENCES plants(id) ON DELETE CASCADE,
            title TEXT NOT NULL,
            task_type TEXT NOT NULL,
            instructions TEXT,
            interval_days INTEGER,
            next_due_at INTEGER,
            reminder_enabled INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE TABLE care_completions (
            id TEXT NOT NULL PRIMARY KEY,
            task_id TEXT NOT NULL REFERENCES care_tasks(id) ON DELETE CASCADE,
            completed_at INTEGER NOT NULL,
            note TEXT
          );
          CREATE TABLE unlocked_achievements (
            achievement_id TEXT NOT NULL PRIMARY KEY,
            unlocked_at INTEGER NOT NULL
          );
          CREATE TABLE app_settings (
            id INTEGER NOT NULL PRIMARY KEY,
            reminders_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_hour INTEGER NOT NULL DEFAULT 9,
            reminder_minute INTEGER NOT NULL DEFAULT 0
          );
          INSERT INTO plants VALUES ('p1', 'Monstera', 'monstera_deliciosa', 'plant_photos/m.jpg', NULL, NULL, 1000, 1000);
          INSERT INTO plants VALUES ('p2', 'Aloe', 'aloe_vera', NULL, 'Location 01', NULL, 1100, 1100);
          INSERT INTO app_settings VALUES (1, 1, 8, 30);
          PRAGMA user_version = 2;
        ''');
      raw.close();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);

      final plants = await (db.select(
        db.plants,
      )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
      // 'Location 01' was already used by p2, so p1 got 'Location 02'.
      expect(plants[0].location, 'Location 02');
      expect(plants[1].location, 'Location 01');

      final settings = await DriftSettingsRepository(database: db)
          .getSettings();
      expect(settings.remindersEnabled, isTrue);
      expect(settings.reminderHour, 8);
      expect(settings.storageLimitMb, 500);

      final migratedPhotos = await db.select(db.plantPhotos).get();
      expect(migratedPhotos.single.plantId, 'p1');
      expect(migratedPhotos.single.location, 'Location 02');
    });

    test('migrates v2 database to v3 backfilling missing locations, plant_photos, and 500MB limit', () async {
      final dbFile = File(p.join(tempDir.path, 'migration_v2.sqlite'));
      final raw = sql.sqlite3.open(dbFile.path);
      raw.execute('''
          CREATE TABLE plants (
            id TEXT NOT NULL PRIMARY KEY,
            display_name TEXT NOT NULL,
            species_id TEXT,
            photo_path TEXT,
            location TEXT,
            notes TEXT,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE TABLE care_tasks (
            id TEXT NOT NULL PRIMARY KEY,
            plant_id TEXT NOT NULL REFERENCES plants(id) ON DELETE CASCADE,
            title TEXT NOT NULL,
            task_type TEXT NOT NULL,
            instructions TEXT,
            interval_days INTEGER,
            next_due_at INTEGER,
            reminder_enabled INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );
          CREATE TABLE care_completions (
            id TEXT NOT NULL PRIMARY KEY,
            task_id TEXT NOT NULL REFERENCES care_tasks(id) ON DELETE CASCADE,
            completed_at INTEGER NOT NULL,
            note TEXT
          );
          CREATE TABLE unlocked_achievements (
            achievement_id TEXT NOT NULL PRIMARY KEY,
            unlocked_at INTEGER NOT NULL
          );
          CREATE TABLE app_settings (
            id INTEGER NOT NULL PRIMARY KEY,
            reminders_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_hour INTEGER NOT NULL DEFAULT 9,
            reminder_minute INTEGER NOT NULL DEFAULT 0
          );
          INSERT INTO plants VALUES ('p1', 'Monstera', 'monstera_deliciosa', 'plant_photos/m.jpg', NULL, NULL, 1000, 1000);
          INSERT INTO plants VALUES ('p2', 'Aloe', 'aloe_vera', NULL, 'Location 01', NULL, 1100, 1100);
          INSERT INTO app_settings VALUES (1, 1, 8, 30);
          PRAGMA user_version = 2;
        ''');
      raw.close();

      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(db.close);

      final plants = await (db.select(
        db.plants,
      )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
      // 'Location 01' was already used by p2, so p1 got 'Location 02'.
      expect(plants[0].location, 'Location 02');
      expect(plants[1].location, 'Location 01');

      final settings = await DriftSettingsRepository(database: db)
          .getSettings();
      expect(settings.remindersEnabled, isTrue);
      expect(settings.reminderHour, 8);
      expect(settings.storageLimitMb, 500);

      final migratedPhotos = await db.select(db.plantPhotos).get();
      expect(migratedPhotos.single.plantId, 'p1');
      expect(migratedPhotos.single.location, 'Location 02');
    });

    test(
      'AppPrivatePhotoStorage imports, resolves, deletes, and blocks traversal',
      () async {
        final storage = AppPrivatePhotoStorage(
          rootDirectoryProvider: () async => tempDir,
        );
        final source = File(p.join(tempDir.path, 'picked.jpg'));
        await source.writeAsBytes([1, 2, 3, 4]);

        final rel = await storage.importPhoto(source.path);
        expect(rel, startsWith('plant_photos/'));
        expect(p.isRelative(rel), isTrue);

        final resolved = await storage.resolvePhotoFile(rel);
        expect(resolved, isNotNull);
        expect(await resolved!.readAsBytes(), [1, 2, 3, 4]);

        await storage.deletePhoto(rel);
        expect(await storage.resolvePhotoFile(rel), isNull);

        expect(
          () => storage.resolvePhotoFile('../escape.jpg'),
          throwsA(isA<PhotoStorageError>()),
        );

        final strangeSource = File(p.join(tempDir.path, 'notes.svg'));
        await strangeSource.writeAsBytes([5, 6, 7]);
        final normalizedRel = await storage.importPhoto(strangeSource.path);
        expect(normalizedRel, endsWith('.jpg'));
      },
    );

    test('createPlant and deletePlant cascade tasks/completions and clean up photo', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final baseStorage = AppPrivatePhotoStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      final storage = _FailingDeletePhotoStorage(baseStorage);
      final clock = FixedClock(DateTime.utc(2026, 6, 1, 9));

      final plantRepo = DriftPlantRepository(
        database: db,
        photoStorage: storage,
        clock: clock,
      );
      final taskRepo = DriftCareTaskRepository(database: db, clock: clock);

      final src = File(p.join(tempDir.path, 'leaf.jpg'));
      await src.writeAsBytes([9, 8, 7]);
      final relPath = await storage.importPhoto(src.path);

      final created = await plantRepo.createPlant(
        PlantDraft.validated(
          displayName: 'Monstera',
          speciesId: 'monstera_deliciosa',
          photoPath: relPath,
        ),
        initialTasks: [
          CareTaskDraft.validated(
            plantId: 'pending',
            title: 'Water',
            taskType: CareTaskType.watering,
            intervalDays: 7,
            nextDueAt: DateTime.utc(2026, 6, 1, 9),
          ),
        ],
      );

      final tasks = await taskRepo.observeTasksForPlant(created.id).first;
      expect(tasks, hasLength(1));
      await taskRepo.completeTask(taskId: tasks.single.id, note: 'Watered');

      await plantRepo.deletePlant(created.id);

      expect(await plantRepo.getPlantById(created.id), isNull);
      expect(await taskRepo.listAllTasks(), isEmpty);
      expect(await taskRepo.listCompletionsForTask(tasks.single.id), isEmpty);
      expect(await storage.resolvePhotoFile(relPath), isNull);
    });

    test(
      'deletePlant does not leave dangling DB record if photo delete fails',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = _FailingDeletePhotoStorage(
          AppPrivatePhotoStorage(rootDirectoryProvider: () async => tempDir),
        );
        final plantRepo = DriftPlantRepository(
          database: db,
          photoStorage: storage,
        );

        final src = File(p.join(tempDir.path, 'leaf2.jpg'));
        await src.writeAsBytes([1, 2]);
        final relPath = await storage.importPhoto(src.path);

        final created = await plantRepo.createPlant(
          PlantDraft.validated(displayName: 'Aloe', photoPath: relPath),
        );

        storage.failDelete = true;
        await expectLater(
          () => plantRepo.deletePlant(created.id),
          throwsA(isA<PhotoStorageError>()),
        );
        expect(await plantRepo.getPlantById(created.id), isNull);
      },
    );

    test(
      'completeTask records completion and advances only the completed task',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = FixedClock(DateTime.utc(2026, 6, 1, 10));
        final storage = AppPrivatePhotoStorage(
          rootDirectoryProvider: () async => tempDir,
        );
        final plantRepo = DriftPlantRepository(
          database: db,
          photoStorage: storage,
          clock: clock,
        );
        final taskRepo = DriftCareTaskRepository(database: db, clock: clock);

        final plant = await plantRepo.createPlant(
          PlantDraft.validated(displayName: 'Pothos'),
        );
        final recurring = await taskRepo.createTask(
          CareTaskDraft.validated(
            plantId: plant.id,
            title: 'Water',
            taskType: CareTaskType.watering,
            intervalDays: 7,
            nextDueAt: DateTime.utc(2026, 6, 1, 9),
          ),
        );
        final oneOff = await taskRepo.createTask(
          CareTaskDraft.validated(
            plantId: plant.id,
            title: 'Repot',
            taskType: CareTaskType.repotting,
            nextDueAt: DateTime.utc(2026, 6, 2, 9),
          ),
        );

        clock.set(DateTime.utc(2026, 6, 5, 14, 0));
        final result = await taskRepo.completeTask(
          taskId: recurring.id,
          note: 'Top soil dry',
        );
        expect(result.completion.note, 'Top soil dry');
        expect(result.updatedTask.nextDueAt, DateTime.utc(2026, 6, 12, 14, 0));

        // Sibling task untouched
        final siblingAfter = await taskRepo.getTaskById(oneOff.id);
        expect(siblingAfter?.nextDueAt, DateTime.utc(2026, 6, 2, 9));

        // Non-recurring completion clears nextDueAt
        final oneOffResult = await taskRepo.completeTask(taskId: oneOff.id);
        expect(oneOffResult.updatedTask.nextDueAt, isNull);
      },
    );

    test('auto-assigns unique Location 01..n when blank and preserves explicit locations', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final storage = AppPrivatePhotoStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      final plantRepo = DriftPlantRepository(
        database: db,
        photoStorage: storage,
      );

      final p1 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos A'),
      );
      final p2 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos B', location: 'Location 03'),
      );
      final p3 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos C'),
      );
      final p4 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos D'),
      );

      expect(p1.location, 'Location 01');
      expect(p2.location, 'Location 03');
      expect(p3.location, 'Location 02');
      expect(p4.location, 'Location 04');
    });

    test('tracks multi-photo location history, 14-day progress, archive, and clear', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FixedClock(DateTime.utc(2026, 6, 1, 9));
      final storage = AppPrivatePhotoStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      final plantRepo = DriftPlantRepository(
        database: db,
        photoStorage: storage,
        clock: clock,
      );
      final photoRepo = DriftPlantPhotoRepository(
        database: db,
        photoStorage: storage,
        clock: clock,
      );

      final src1 = File(p.join(tempDir.path, 'day1.jpg'));
      await src1.writeAsBytes(List<int>.filled(2048, 1));
      final rel1 = await storage.importPhoto(src1.path);

      final plant = await plantRepo.createPlant(
        PlantDraft.validated(
          displayName: 'Monstera',
          location: 'Living Room',
          photoPath: rel1,
        ),
        initialPhotoSizeBytes: 2048,
        initialPhotoAnalysis: const AiPlantAnalysis(
          identifiedName: 'Monstera Deliciosa',
          confidence: AiConfidence.high,
          healthSummary: 'One lower leaf yellowing.',
          possibleIssues: ['Yellow lower leaf'],
          careSuggestions: ['Check soil drainage'],
          modelUsed: 'gpt-4o-mini',
        ),
      );

      // Two weeks later at the same location
      clock.advance(const Duration(days: 14));
      final src2 = File(p.join(tempDir.path, 'day15.jpg'));
      await src2.writeAsBytes(List<int>.filled(4096, 2));
      final rel2 = await storage.importPhoto(src2.path);

      await photoRepo.addPhotoToPlant(
        plantId: plant.id,
        location: 'Living Room',
        photoPath: rel2,
        sizeBytes: 4096,
        analysis: const AiPlantAnalysis(
          identifiedName: 'Monstera Deliciosa',
          confidence: AiConfidence.high,
          healthSummary: 'New healthy leaf unfurling.',
          possibleIssues: [],
          careSuggestions: ['Continue weekly watering checks'],
          modelUsed: 'gpt-4o-mini',
        ),
      );

      final history = await photoRepo.listPhotosForPlant(plant.id);
      expect(history, hasLength(2));

      final comparison = buildPhotoProgressComparison(
        history,
        locationFilter: 'Living Room',
      );
      expect(comparison, isNotNull);
      expect(comparison!.daysElapsed, 14);
      expect(comparison.resolvedIssues, ['Yellow lower leaf']);
      expect(comparison.newIssues, isEmpty);

      var usage = await photoRepo.getStorageUsage();
      expect(usage.activeBytes, 6144);
      expect(usage.archivedBytes, 0);
      expect(usage.limitMb, 500);

      // Archive older photo (keeps latest active)
      final archivedCount = await photoRepo.archiveOlderPhotos(
        keepLatestPerPlant: 1,
      );
      expect(archivedCount, 1);

      usage = await photoRepo.getStorageUsage();
      expect(usage.activeBytes, 4096);
      expect(usage.archivedBytes, 2048);
      expect(usage.activePhotoCount, 1);
      expect(usage.archivedPhotoCount, 1);

      // Clear archived photo from disk while preserving plant
      final clearedCount = await photoRepo.clearArchivedPhotos();
      expect(clearedCount, 1);
      usage = await photoRepo.getStorageUsage();
      expect(usage.archivedBytes, 0);
      expect(usage.archivedPhotoCount, 0);
      expect(await plantRepo.getPlantById(plant.id), isNotNull);
    });

    test('auto-assigns unique Location 01..n when blank and preserves explicit locations', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final storage = AppPrivatePhotoStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      final plantRepo = DriftPlantRepository(
        database: db,
        photoStorage: storage,
      );

      final p1 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos A'),
      );
      final p2 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos B', location: 'Location 03'),
      );
      final p3 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos C'),
      );
      final p4 = await plantRepo.createPlant(
        PlantDraft.validated(displayName: 'Pothos D'),
      );

      expect(p1.location, 'Location 01');
      expect(p2.location, 'Location 03');
      expect(p3.location, 'Location 02');
      expect(p4.location, 'Location 04');
    });

    test('tracks multi-photo location history, 14-day progress, archive, and clear', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FixedClock(DateTime.utc(2026, 6, 1, 9));
      final storage = AppPrivatePhotoStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      final plantRepo = DriftPlantRepository(
        database: db,
        photoStorage: storage,
        clock: clock,
      );
      final photoRepo = DriftPlantPhotoRepository(
        database: db,
        photoStorage: storage,
        clock: clock,
      );

      final src1 = File(p.join(tempDir.path, 'day1.jpg'));
      await src1.writeAsBytes(List<int>.filled(2048, 1));
      final rel1 = await storage.importPhoto(src1.path);

      final plant = await plantRepo.createPlant(
        PlantDraft.validated(
          displayName: 'Monstera',
          location: 'Living Room',
          photoPath: rel1,
        ),
        initialPhotoSizeBytes: 2048,
        initialPhotoAnalysis: const AiPlantAnalysis(
          identifiedName: 'Monstera Deliciosa',
          confidence: AiConfidence.high,
          healthSummary: 'One lower leaf yellowing.',
          possibleIssues: ['Yellow lower leaf'],
          careSuggestions: ['Check soil drainage'],
          modelUsed: 'gpt-4o-mini',
        ),
      );

      // Two weeks later at the same location
      clock.advance(const Duration(days: 14));
      final src2 = File(p.join(tempDir.path, 'day15.jpg'));
      await src2.writeAsBytes(List<int>.filled(4096, 2));
      final rel2 = await storage.importPhoto(src2.path);

      await photoRepo.addPhotoToPlant(
        plantId: plant.id,
        location: 'Living Room',
        photoPath: rel2,
        sizeBytes: 4096,
        analysis: const AiPlantAnalysis(
          identifiedName: 'Monstera Deliciosa',
          confidence: AiConfidence.high,
          healthSummary: 'New healthy leaf unfurling.',
          possibleIssues: [],
          careSuggestions: ['Continue weekly watering checks'],
          modelUsed: 'gpt-4o-mini',
        ),
      );

      final history = await photoRepo.listPhotosForPlant(plant.id);
      expect(history, hasLength(2));

      final comparison = buildPhotoProgressComparison(
        history,
        locationFilter: 'Living Room',
      );
      expect(comparison, isNotNull);
      expect(comparison!.daysElapsed, 14);
      expect(comparison.resolvedIssues, ['Yellow lower leaf']);
      expect(comparison.newIssues, isEmpty);

      var usage = await photoRepo.getStorageUsage();
      expect(usage.activeBytes, 6144);
      expect(usage.archivedBytes, 0);
      expect(usage.limitMb, 500);

      // Archive older photo (keeps latest active)
      final archivedCount = await photoRepo.archiveOlderPhotos(
        keepLatestPerPlant: 1,
      );
      expect(archivedCount, 1);

      usage = await photoRepo.getStorageUsage();
      expect(usage.activeBytes, 4096);
      expect(usage.archivedBytes, 2048);
      expect(usage.activePhotoCount, 1);
      expect(usage.archivedPhotoCount, 1);

      // Clear archived photo from disk while preserving plant
      final clearedCount = await photoRepo.clearArchivedPhotos();
      expect(clearedCount, 1);
      usage = await photoRepo.getStorageUsage();
      expect(usage.archivedBytes, 0);
      expect(usage.archivedPhotoCount, 0);
      expect(await plantRepo.getPlantById(plant.id), isNotNull);
    });
  });
}
