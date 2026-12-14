import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Current OS notification permission status exposed to Settings and task forms.
enum NotificationPermissionState {
  granted,
  denied,
  permanentlyDenied,
  unavailable,
}

/// Deterministic positive 31-bit notification ID derived from a task UUID.
int notificationIdFromTaskId(String taskId) {
  var hash = 0x811c9dc5;
  for (final codeUnit in taskId.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final masked = hash & 0x7FFFFFFF;
  return masked == 0 ? 1 : masked;
}

/// Computes the local [tz.TZDateTime] to fire a reminder for [task].
///
/// Uses the local calendar date of [task.nextDueAt] paired with the user's
/// preferred [settings.reminderHour]:[settings.reminderMinute], rebuilding cleanly
/// across timezone and DST transitions.
tz.TZDateTime? computeReminderScheduleLocal({
  required CareTask task,
  required AppSettings settings,
  required tz.Location location,
  required DateTime nowUtc,
}) {
  final dueUtc = task.nextDueAt;
  if (!settings.remindersEnabled || !task.reminderEnabled || dueUtc == null) {
    return null;
  }

  final dueLocal = tz.TZDateTime.from(dueUtc.toUtc(), location);
  final candidate = tz.TZDateTime(
    location,
    dueLocal.year,
    dueLocal.month,
    dueLocal.day,
    settings.reminderHour,
    settings.reminderMinute,
  );

  final nowLocal = tz.TZDateTime.from(nowUtc.toUtc(), location);
  if (!candidate.isAfter(nowLocal)) {
    return null;
  }
  return candidate;
}

/// Domain contract for opt-in local care reminders.
abstract interface class ReminderScheduler {
  Future<void> initialize();

  Future<NotificationPermissionState> checkPermissionStatus();

  Future<NotificationPermissionState> requestPermission();

  Future<bool> openSystemNotificationSettings();

  /// Reconciles all pending notifications against authoritative DB state.
  Future<void> reconcileAll({
    required AppSettings settings,
    required List<CareTask> tasks,
    required Map<String, Plant> plantsById,
    required DateTime nowUtc,
  });

  /// Schedules or updates a single task reminder, or cancels it if disabled.
  Future<void> syncTaskReminder({
    required CareTask task,
    required Plant? plant,
    required AppSettings settings,
    required DateTime nowUtc,
  });

  Future<void> cancelTaskReminder(String taskId);

  Future<void> cancelPlantReminders(Iterable<String> taskIds);
}

/// Local notification adapter backed by `flutter_local_notifications`.
final class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'plant_care_reminders';
  static const String _channelName = 'Plant care reminders';
  static const String _channelDescription =
      'Optional reminders when a household plant care task is due.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _timezoneReady = false;

  Future<void> _ensureTimezones() async {
    if (_timezoneReady) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    _timezoneReady = true;
  }

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _ensureTimezones();
      const androidSettings = AndroidInitializationSettings('ic_stat_plant');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (error) {
      throw ReminderError(
        'Could not initialize notification scheduler.',
        cause: error,
      );
    }
  }

  @override
  Future<NotificationPermissionState> checkPermissionStatus() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return NotificationPermissionState.unavailable;
    }
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final enabled = await androidImpl?.areNotificationsEnabled();
      if (enabled == true) {
        return NotificationPermissionState.granted;
      }
      final status = await Permission.notification.status;
      if (status.isGranted || status.isProvisional) {
        return NotificationPermissionState.granted;
      }
      if (status.isPermanentlyDenied) {
        return NotificationPermissionState.permanentlyDenied;
      }
      return NotificationPermissionState.denied;
    } catch (_) {
      return NotificationPermissionState.unavailable;
    }
  }

  @override
  Future<NotificationPermissionState> requestPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return NotificationPermissionState.unavailable;
    }
    try {
      await initialize();
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await androidImpl?.requestNotificationsPermission();
      if (granted == true) {
        return NotificationPermissionState.granted;
      }
      final status = await Permission.notification.status;
      if (status.isPermanentlyDenied) {
        return NotificationPermissionState.permanentlyDenied;
      }
      return NotificationPermissionState.denied;
    } catch (error) {
      throw ReminderError(
        'Could not request notification permission.',
        cause: error,
      );
    }
  }

  @override
  Future<bool> openSystemNotificationSettings() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> reconcileAll({
    required AppSettings settings,
    required List<CareTask> tasks,
    required Map<String, Plant> plantsById,
    required DateTime nowUtc,
  }) async {
    try {
      await initialize();
      await _plugin.cancelAllPendingNotifications();
      if (!settings.remindersEnabled) {
        return;
      }
      final permission = await checkPermissionStatus();
      if (permission != NotificationPermissionState.granted) {
        return;
      }
      for (final task in tasks) {
        await syncTaskReminder(
          task: task,
          plant: plantsById[task.plantId],
          settings: settings,
          nowUtc: nowUtc,
        );
      }
    } on ReminderError {
      rethrow;
    } catch (error) {
      throw ReminderError(
        'Could not synchronize plant care reminders.',
        cause: error,
      );
    }
  }

  @override
  Future<void> syncTaskReminder({
    required CareTask task,
    required Plant? plant,
    required AppSettings settings,
    required DateTime nowUtc,
  }) async {
    try {
      await initialize();
      final id = notificationIdFromTaskId(task.id);
      await _plugin.cancel(id: id);

      if (!settings.remindersEnabled || !task.reminderEnabled) {
        return;
      }
      final permission = await checkPermissionStatus();
      if (permission != NotificationPermissionState.granted) {
        return;
      }

      final scheduledDate = computeReminderScheduleLocal(
        task: task,
        settings: settings,
        location: tz.local,
        nowUtc: nowUtc,
      );
      if (scheduledDate == null) {
        return;
      }

      final plantLabel = plant?.displayName ?? 'Your plant';
      // Keep notification text concise and exclude private notes.
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: '${task.title} · $plantLabel',
        body: 'Scheduled plant care is ready when you are.',
        payload: task.plantId,
      );
    } on ReminderError {
      rethrow;
    } catch (error) {
      throw ReminderError(
        'Could not schedule reminder for "${task.title}".',
        cause: error,
      );
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    try {
      await initialize();
      await _plugin.cancel(id: notificationIdFromTaskId(taskId));
    } catch (error) {
      throw ReminderError('Could not cancel reminder.', cause: error);
    }
  }

  @override
  Future<void> cancelPlantReminders(Iterable<String> taskIds) async {
    for (final taskId in taskIds) {
      await cancelTaskReminder(taskId);
    }
  }
}
