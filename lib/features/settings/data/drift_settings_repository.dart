import 'package:drift/drift.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';

/// Drift-backed settings repository storing reminder and storage preferences locally.
final class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository({required AppDatabase database}) : _db = database;

  static const int _singletonId = 1;
  final AppDatabase _db;

  AppSettings _mapRow(AppSettingsRow? row) {
    if (row == null) return const AppSettings();
    return AppSettings(
      remindersEnabled: row.remindersEnabled,
      reminderHour: row.reminderHour,
      reminderMinute: row.reminderMinute,
      storageLimitMb: row.storageLimitMb,
    );
  }

  @override
  Stream<AppSettings> observeSettings() {
    return (_db.select(_db.appSettingsTable)
          ..where((t) => t.id.equals(_singletonId)))
        .watchSingleOrNull()
        .map(_mapRow);
  }

  @override
  Future<AppSettings> getSettings() async {
    try {
      final row = await (_db.select(
        _db.appSettingsTable,
      )..where((t) => t.id.equals(_singletonId))).getSingleOrNull();
      return _mapRow(row);
    } catch (error) {
      throw DatabaseError('Could not load app settings.', cause: error);
    }
  }

  @override
  Future<AppSettings> updateSettings(AppSettings settings) async {
    if (settings.reminderHour < 0 || settings.reminderHour > 23) {
      throw const ValidationError('Reminder hour must be between 0 and 23.');
    }
    if (settings.reminderMinute < 0 || settings.reminderMinute > 59) {
      throw const ValidationError('Reminder minute must be between 0 and 59.');
    }
    if (settings.storageLimitMb < 50 || settings.storageLimitMb > 100000) {
      throw const ValidationError(
        'Storage limit must be between 50 MB and 100,000 MB.',
      );
    }

    try {
      await _db
          .into(_db.appSettingsTable)
          .insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              id: const Value(_singletonId),
              remindersEnabled: Value(settings.remindersEnabled),
              reminderHour: Value(settings.reminderHour),
              reminderMinute: Value(settings.reminderMinute),
              storageLimitMb: Value(settings.storageLimitMb),
            ),
          );
      return settings;
    } catch (error) {
      throw DatabaseError('Could not save app settings.', cause: error);
    }
  }
}
