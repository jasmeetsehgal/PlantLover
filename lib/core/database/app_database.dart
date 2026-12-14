import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('PlantRow')
class Plants extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().named('display_name')();
  TextColumn get speciesId => text().named('species_id').nullable()();
  TextColumn get photoPath => text().named('photo_path').nullable()();
  TextColumn get location => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PlantPhotoRow')
@TableIndex(
  name: 'idx_plant_photos_plant_captured',
  columns: {#plantId, #capturedAt},
)
@TableIndex(
  name: 'idx_plant_photos_plant_location',
  columns: {#plantId, #location},
)
class PlantPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get plantId => text()
      .named('plant_id')
      .references(Plants, #id, onDelete: KeyAction.cascade)();
  TextColumn get plantNameSnapshot => text().named('plant_name_snapshot')();
  TextColumn get location => text()();
  TextColumn get photoPath => text().named('photo_path')();
  IntColumn get sizeBytes =>
      integer().named('size_bytes').withDefault(const Constant(0))();
  IntColumn get capturedAt => integer().named('captured_at')();
  BoolColumn get isArchived =>
      boolean().named('is_archived').withDefault(const Constant(false))();
  IntColumn get archivedAt => integer().named('archived_at').nullable()();
  TextColumn get aiIdentifiedName =>
      text().named('ai_identified_name').nullable()();
  TextColumn get aiConfidence => text().named('ai_confidence').nullable()();
  TextColumn get aiHealthSummary =>
      text().named('ai_health_summary').nullable()();
  TextColumn get aiPossibleIssues =>
      text().named('ai_possible_issues').nullable()();
  TextColumn get aiCareSuggestions =>
      text().named('ai_care_suggestions').nullable()();
  TextColumn get aiModel => text().named('ai_model').nullable()();
  IntColumn get analyzedAt => integer().named('analyzed_at').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CareTaskRow')
@TableIndex(name: 'idx_care_tasks_plant_id', columns: {#plantId})
@TableIndex(name: 'idx_care_tasks_next_due_at', columns: {#nextDueAt})
class CareTasks extends Table {
  TextColumn get id => text()();
  TextColumn get plantId => text()
      .named('plant_id')
      .references(Plants, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get taskType => text().named('task_type')();
  TextColumn get instructions => text().nullable()();
  IntColumn get intervalDays => integer().named('interval_days').nullable()();
  IntColumn get nextDueAt => integer().named('next_due_at').nullable()();
  BoolColumn get reminderEnabled =>
      boolean().named('reminder_enabled').withDefault(const Constant(false))();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CareCompletionRow')
@TableIndex(
  name: 'idx_care_completions_task_completed',
  columns: {#taskId, #completedAt},
)
class CareCompletions extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text()
      .named('task_id')
      .references(CareTasks, #id, onDelete: KeyAction.cascade)();
  IntColumn get completedAt => integer().named('completed_at')();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('UnlockedAchievementRow')
class UnlockedAchievements extends Table {
  TextColumn get achievementId => text().named('achievement_id')();
  IntColumn get unlockedAt => integer().named('unlocked_at')();

  @override
  Set<Column<Object>> get primaryKey => {achievementId};
}

@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  IntColumn get id => integer()();
  BoolColumn get remindersEnabled =>
      boolean().named('reminders_enabled').withDefault(const Constant(false))();
  IntColumn get reminderHour =>
      integer().named('reminder_hour').withDefault(const Constant(9))();
  IntColumn get reminderMinute =>
      integer().named('reminder_minute').withDefault(const Constant(0))();
  IntColumn get storageLimitMb =>
      integer().named('storage_limit_mb').withDefault(const Constant(500))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Plants,
    PlantPhotos,
    CareTasks,
    CareCompletions,
    UnlockedAchievements,
    AppSettingsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Constructor for isolated unit and migration tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(appSettingsTable);
      } else if (from < 3) {
        await m.addColumn(appSettingsTable, appSettingsTable.storageLimitMb);
      }

      if (from < 3) {
        await _backfillMissingPlantLocations();
        await m.alterTable(TableMigration(plants));
        await m.createTable(plantPhotos);
        await _backfillExistingPlantPhotos();
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _backfillMissingPlantLocations() async {
    final existing = await customSelect(
      'SELECT id, location FROM plants ORDER BY created_at ASC, id ASC',
    ).get();

    final usedLocations = <String>{
      for (final row in existing)
        if ((row.readNullable<String>('location') ?? '').trim().isNotEmpty)
          row.read<String>('location').trim().toLowerCase(),
    };

    var counter = 1;
    for (final row in existing) {
      final rawLocation = (row.readNullable<String>('location') ?? '').trim();
      if (rawLocation.isNotEmpty) continue;

      String candidate;
      do {
        candidate = 'Location ${counter.toString().padLeft(2, '0')}';
        counter++;
      } while (usedLocations.contains(candidate.toLowerCase()));
      usedLocations.add(candidate.toLowerCase());

      await customUpdate(
        'UPDATE plants SET location = ? WHERE id = ?',
        variables: [
          Variable.withString(candidate),
          Variable.withString(row.read<String>('id')),
        ],
        updates: {plants},
      );
    }
  }

  Future<void> _backfillExistingPlantPhotos() async {
    final rows = await customSelect(
      'SELECT id, display_name, location, photo_path, created_at FROM plants WHERE photo_path IS NOT NULL AND TRIM(photo_path) != \'\'',
    ).get();

    for (final row in rows) {
      final plantId = row.read<String>('id');
      await customInsert(
        'INSERT OR IGNORE INTO plant_photos (id, plant_id, plant_name_snapshot, location, photo_path, size_bytes, captured_at, is_archived) VALUES (?, ?, ?, ?, ?, 0, ?, 0)',
        variables: [
          Variable.withString('migrated_$plantId'),
          Variable.withString(plantId),
          Variable.withString(row.read<String>('display_name')),
          Variable.withString(row.read<String>('location')),
          Variable.withString(row.read<String>('photo_path')),
          Variable.withInt(row.read<int>('created_at')),
        ],
        updates: {plantPhotos},
      );
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'plant_lover.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}
