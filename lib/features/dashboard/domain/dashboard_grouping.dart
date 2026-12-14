import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';

/// A care task paired with its owning plant for dashboard presentation.
final class DashboardTaskItem {
  const DashboardTaskItem({
    required this.task,
    required this.plant,
    required this.localDueDate,
    required this.isOverdueDate,
  });

  final CareTask task;
  final Plant plant;
  final DateTime localDueDate;

  /// True when the task's local calendar due date is strictly earlier than
  /// today's local calendar date.
  final bool isOverdueDate;
}

/// Group of upcoming tasks sharing one future local calendar date.
final class UpcomingDateGroup {
  const UpcomingDateGroup({required this.localDate, required this.items});

  final DateTime localDate;
  final List<DashboardTaskItem> items;
}

/// Organized dashboard view model grouped using device-local calendar dates.
final class DashboardSummary {
  const DashboardSummary({
    required this.overdue,
    required this.dueToday,
    required this.upcomingGroups,
    required this.totalPlants,
    required this.totalScheduledTasks,
  });

  final List<DashboardTaskItem> overdue;
  final List<DashboardTaskItem> dueToday;
  final List<UpcomingDateGroup> upcomingGroups;
  final int totalPlants;
  final int totalScheduledTasks;

  bool get hasAnyTasks =>
      overdue.isNotEmpty || dueToday.isNotEmpty || upcomingGroups.isNotEmpty;
}

/// Groups and sorts scheduled tasks by device-local calendar date.
///
/// Within every group, tasks sort by due time, then plant name, then task title.
DashboardSummary buildDashboardSummary({
  required List<Plant> plants,
  required List<CareTask> tasks,
  required DateTime nowUtc,
}) {
  final plantsById = {for (final plant in plants) plant.id: plant};
  final todayLocal = nowUtc.toLocalDateOnly();

  final overdue = <DashboardTaskItem>[];
  final dueToday = <DashboardTaskItem>[];
  final upcomingByDate = <DateTime, List<DashboardTaskItem>>{};
  var scheduledCount = 0;

  for (final task in tasks) {
    final dueUtc = task.nextDueAt;
    final plant = plantsById[task.plantId];
    if (dueUtc == null || plant == null) continue;

    scheduledCount++;
    final dueLocalDate = dueUtc.toLocalDateOnly();
    final isOverdueDate = dueLocalDate.isBefore(todayLocal);
    final item = DashboardTaskItem(
      task: task,
      plant: plant,
      localDueDate: dueLocalDate,
      isOverdueDate: isOverdueDate,
    );

    if (isOverdueDate) {
      overdue.add(item);
    } else if (dueLocalDate == todayLocal) {
      dueToday.add(item);
    } else {
      upcomingByDate
          .putIfAbsent(dueLocalDate, () => <DashboardTaskItem>[])
          .add(item);
    }
  }

  int compareItems(DashboardTaskItem a, DashboardTaskItem b) {
    final dueCompare = a.task.nextDueAt!.compareTo(b.task.nextDueAt!);
    if (dueCompare != 0) return dueCompare;
    final plantCompare = a.plant.displayName.toLowerCase().compareTo(
      b.plant.displayName.toLowerCase(),
    );
    if (plantCompare != 0) return plantCompare;
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  }

  overdue.sort(compareItems);
  dueToday.sort(compareItems);

  final sortedUpcomingDates = upcomingByDate.keys.toList()..sort();
  final upcomingGroups = <UpcomingDateGroup>[
    for (final date in sortedUpcomingDates)
      UpcomingDateGroup(
        localDate: date,
        items: upcomingByDate[date]!..sort(compareItems),
      ),
  ];

  return DashboardSummary(
    overdue: List.unmodifiable(overdue),
    dueToday: List.unmodifiable(dueToday),
    upcomingGroups: List.unmodifiable(upcomingGroups),
    totalPlants: plants.length,
    totalScheduledTasks: scheduledCount,
  );
}
