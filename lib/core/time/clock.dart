/// Clock abstraction so domain logic and UI stay deterministic under test.
abstract interface class Clock {
  DateTime nowUtc();
}

/// Production clock backed by the device system clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// Test clock with a controllable instant.
final class FixedClock implements Clock {
  FixedClock(DateTime instant) : _instant = instant.toUtc();

  DateTime _instant;

  @override
  DateTime nowUtc() => _instant;

  void advance(Duration duration) {
    _instant = _instant.add(duration);
  }

  void set(DateTime instant) {
    _instant = instant.toUtc();
  }
}

/// Calendar-day and UTC conversion helpers for local-date grouping and due dates.
extension LocalCalendarDate on DateTime {
  /// Returns the local calendar date stripped to midnight local time.
  DateTime toLocalDateOnly() {
    final local = toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Epoch milliseconds in UTC.
  int get utcEpochMillis => toUtc().millisecondsSinceEpoch;
}

/// Computes the initial UTC due instant for a new recurring care task.
///
/// Uses the current local calendar day at [reminderHour]:[reminderMinute] when
/// [remindersEnabled] is true, or local start-of-day (00:00) when reminders are
/// off, then converts to UTC.
DateTime initialDueInstantUtc({
  required DateTime nowUtc,
  required bool remindersEnabled,
  required int reminderHour,
  required int reminderMinute,
}) {
  final localNow = nowUtc.toLocal();
  final targetLocal = remindersEnabled
      ? DateTime(
          localNow.year,
          localNow.month,
          localNow.day,
          reminderHour,
          reminderMinute,
        )
      : DateTime(localNow.year, localNow.month, localNow.day);
  return targetLocal.toUtc();
}
