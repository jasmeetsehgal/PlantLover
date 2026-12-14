/// Local app settings for reminders and photo storage quota.
final class AppSettings {
  const AppSettings({
    this.remindersEnabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.storageLimitMb = defaultStorageLimitMb,
  });

  static const int defaultStorageLimitMb = 500;

  /// Reminders are strictly opt-in and default to off.
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  /// Active photo storage limit in megabytes (starts at 500 MB).
  final int storageLimitMb;

  int get storageLimitBytes => storageLimitMb * 1024 * 1024;

  AppSettings copyWith({
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? storageLimitMb,
  }) {
    return AppSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      storageLimitMb: storageLimitMb ?? this.storageLimitMb,
    );
  }
}

abstract interface class SettingsRepository {
  Stream<AppSettings> observeSettings();

  Future<AppSettings> getSettings();

  Future<AppSettings> updateSettings(AppSettings settings);
}
