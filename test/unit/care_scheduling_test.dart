import 'package:flutter_test/flutter_test.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/dashboard/domain/dashboard_grouping.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';

void main() {
  Plant makePlant(String id, String name) {
    final now = DateTime.utc(2026, 6, 1, 10);
    return Plant(
      id: id,
      displayName: name,
      location: 'Location 01',
      createdAt: now,
      updatedAt: now,
    );
  }

  CareTask makeTask({
    required String id,
    required String plantId,
    required String title,
    int? intervalDays,
    DateTime? nextDueAt,
  }) {
    final now = DateTime.utc(2026, 6, 1, 10);
    return CareTask(
      id: id,
      plantId: plantId,
      title: title,
      taskType: CareTaskType.watering,
      intervalDays: intervalDays,
      nextDueAt: nextDueAt,
      reminderEnabled: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('Care scheduling & due calculations', () {
    test(
      'initialDueInstantUtc uses local start-of-day when reminders are off',
      () {
        final nowLocal = DateTime(2026, 6, 15, 14, 30);
        final due = initialDueInstantUtc(
          nowUtc: nowLocal.toUtc(),
          remindersEnabled: false,
          reminderHour: 9,
          reminderMinute: 15,
        );
        expect(due.isUtc, isTrue);
        expect(due.toLocal(), DateTime(2026, 6, 15, 0, 0));
      },
    );

    test(
      'initialDueInstantUtc uses preferred local reminder time when enabled',
      () {
        final nowLocal = DateTime(2026, 6, 15, 14, 30);
        final due = initialDueInstantUtc(
          nowUtc: nowLocal.toUtc(),
          remindersEnabled: true,
          reminderHour: 8,
          reminderMinute: 45,
        );
        expect(due.isUtc, isTrue);
        expect(due.toLocal(), DateTime(2026, 6, 15, 8, 45));
      },
    );

    test(
      'calculateNextDueAtOnCompletion advances recurring and clears one-off',
      () {
        final completed = DateTime.utc(2026, 6, 10, 11, 20);
        expect(
          calculateNextDueAtOnCompletion(
            completedAtUtc: completed,
            intervalDays: 7,
          ),
          DateTime.utc(2026, 6, 17, 11, 20),
        );
        expect(
          calculateNextDueAtOnCompletion(
            completedAtUtc: completed,
            intervalDays: null,
          ),
          isNull,
        );
      },
    );

    test(
      'CareTask.dueStatusAt classifies overdue, upcoming, and unscheduled',
      () {
        final now = DateTime.utc(2026, 6, 10, 12, 0);
        final overdueTask = makeTask(
          id: '1',
          plantId: 'p1',
          title: 'Water',
          nextDueAt: now.subtract(const Duration(seconds: 1)),
        );
        final exactTask = makeTask(
          id: '2',
          plantId: 'p1',
          title: 'Water',
          nextDueAt: now,
        );
        final unscheduledTask = makeTask(
          id: '3',
          plantId: 'p1',
          title: 'Repot',
          nextDueAt: null,
        );

        expect(overdueTask.dueStatusAt(now), DueStatus.overdue);
        expect(exactTask.dueStatusAt(now), DueStatus.upcoming);
        expect(unscheduledTask.dueStatusAt(now), DueStatus.unscheduled);
      },
    );

    test(
      'buildDashboardSummary groups by local calendar dates around midnight',
      () {
        final plantB = makePlant('b', 'Zebra Plant');
        final plantA = makePlant('a', 'Aloe');

        final nowLocal = DateTime(2026, 6, 10, 23, 55);
        final todayStart = DateTime(2026, 6, 10, 0, 1);
        final todayLate = DateTime(2026, 6, 10, 23, 59);
        final yesterdayLate = DateTime(2026, 6, 9, 23, 58);
        final tomorrowEarly = DateTime(2026, 6, 11, 0, 5);

        final tasks = [
          makeTask(
            id: 't1',
            plantId: 'b',
            title: 'Water B',
            intervalDays: 7,
            nextDueAt: todayStart.toUtc(),
          ),
          makeTask(
            id: 't2',
            plantId: 'a',
            title: 'Water A',
            intervalDays: 7,
            nextDueAt: todayStart.toUtc(),
          ),
          makeTask(
            id: 't3',
            plantId: 'a',
            title: 'Mist',
            intervalDays: 3,
            nextDueAt: todayLate.toUtc(),
          ),
          makeTask(
            id: 't4',
            plantId: 'a',
            title: 'Old Task',
            intervalDays: 7,
            nextDueAt: yesterdayLate.toUtc(),
          ),
          makeTask(
            id: 't5',
            plantId: 'b',
            title: 'Tomorrow Task',
            intervalDays: 7,
            nextDueAt: tomorrowEarly.toUtc(),
          ),
        ];

        final summary = buildDashboardSummary(
          plants: [plantB, plantA],
          tasks: tasks,
          nowUtc: nowLocal.toUtc(),
        );

        expect(summary.overdue.map((e) => e.task.id), ['t4']);
        // Sorted by due time, then plant name ('Aloe' before 'Zebra Plant')
        expect(summary.dueToday.map((e) => e.task.id), ['t2', 't1', 't3']);
        expect(summary.upcomingGroups.length, 1);
        expect(summary.upcomingGroups.first.localDate, DateTime(2026, 6, 11));
        expect(summary.upcomingGroups.first.items.map((e) => e.task.id), [
          't5',
        ]);
      },
    );
  });
}
