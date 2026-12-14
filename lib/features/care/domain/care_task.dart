import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/care/domain/care_task_type.dart';

export 'package:plant_lover/features/care/domain/care_task_type.dart';

/// Instant-level due status for a scheduled care task.
enum DueStatus { overdue, upcoming, unscheduled }

/// Domain entity for a plant's care task.
final class CareTask {
  const CareTask({
    required this.id,
    required this.plantId,
    required this.title,
    required this.taskType,
    this.instructions,
    this.intervalDays,
    this.nextDueAt,
    required this.reminderEnabled,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String plantId;
  final String title;
  final CareTaskType taskType;
  final String? instructions;
  final int? intervalDays;
  final DateTime? nextDueAt;
  final bool reminderEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRecurring => intervalDays != null && intervalDays! > 0;

  /// Returns [DueStatus.overdue] when [nextDueAt] is earlier than [nowUtc].
  DueStatus dueStatusAt(DateTime nowUtc) {
    final due = nextDueAt;
    if (due == null) return DueStatus.unscheduled;
    return due.isBefore(nowUtc.toUtc())
        ? DueStatus.overdue
        : DueStatus.upcoming;
  }
}

/// Domain entity for a recorded care completion event.
final class CareCompletion {
  const CareCompletion({
    required this.id,
    required this.taskId,
    required this.completedAt,
    this.note,
  });

  final String id;
  final String taskId;
  final DateTime completedAt;
  final String? note;
}

/// Result returned when completing a care task transactionally.
final class CompleteTaskResult {
  const CompleteTaskResult({
    required this.completion,
    required this.updatedTask,
  });

  final CareCompletion completion;
  final CareTask updatedTask;
}

/// Validated input for creating or updating a care task.
final class CareTaskDraft {
  CareTaskDraft._({
    required this.plantId,
    required this.title,
    required this.taskType,
    required this.instructions,
    required this.intervalDays,
    required this.nextDueAt,
    required this.reminderEnabled,
  });

  factory CareTaskDraft.validated({
    required String plantId,
    required String title,
    required CareTaskType taskType,
    String? instructions,
    int? intervalDays,
    DateTime? nextDueAt,
    bool reminderEnabled = false,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const ValidationError('Task title is required.', field: 'title');
    }
    if (trimmedTitle.length > 80) {
      throw const ValidationError(
        'Task title must be 80 characters or fewer.',
        field: 'title',
      );
    }
    final normalizedInstructions = _normalizeOptional(instructions);
    if (normalizedInstructions != null &&
        normalizedInstructions.length > 1000) {
      throw const ValidationError(
        'Instructions must be 1000 characters or fewer.',
        field: 'instructions',
      );
    }
    if (intervalDays != null && intervalDays <= 0) {
      throw const ValidationError(
        'Repeat interval must be at least 1 day.',
        field: 'intervalDays',
      );
    }
    if (intervalDays != null && intervalDays > 3650) {
      throw const ValidationError(
        'Repeat interval must be 3650 days or fewer.',
        field: 'intervalDays',
      );
    }

    return CareTaskDraft._(
      plantId: plantId,
      title: trimmedTitle,
      taskType: taskType,
      instructions: normalizedInstructions,
      intervalDays: intervalDays,
      nextDueAt: nextDueAt?.toUtc(),
      reminderEnabled: reminderEnabled,
    );
  }

  final String plantId;
  final String title;
  final CareTaskType taskType;
  final String? instructions;
  final int? intervalDays;
  final DateTime? nextDueAt;
  final bool reminderEnabled;
}

String? _normalizeOptional(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Validates an optional completion note at the domain boundary.
String? validateCompletionNote(String? rawNote) {
  final normalized = _normalizeOptional(rawNote);
  if (normalized != null && normalized.length > 500) {
    throw const ValidationError(
      'Completion note must be 500 characters or fewer.',
      field: 'note',
    );
  }
  return normalized;
}

/// Calculates the next due UTC instant upon completion.
///
/// Recurring tasks advance to [completedAtUtc] plus [intervalDays] days;
/// non-recurring tasks clear [nextDueAt] to null.
DateTime? calculateNextDueAtOnCompletion({
  required DateTime completedAtUtc,
  required int? intervalDays,
}) {
  if (intervalDays == null || intervalDays <= 0) {
    return null;
  }
  return completedAtUtc.toUtc().add(Duration(days: intervalDays));
}

/// Persistence contract for plant care tasks and completion history.
abstract interface class CareTaskRepository {
  Stream<List<CareTask>> observeAllTasks();

  Stream<List<CareTask>> observeTasksForPlant(String plantId);

  Future<CareTask?> getTaskById(String taskId);

  Future<List<CareTask>> listAllTasks();

  Future<CareTask> createTask(CareTaskDraft draft);

  Future<CareTask> updateTask(String taskId, CareTaskDraft draft);

  Future<void> deleteTask(String taskId);

  /// Inserts a completion record and updates `next_due_at` in one transaction.
  Future<CompleteTaskResult> completeTask({
    required String taskId,
    String? note,
  });

  Stream<List<CareCompletion>> observeCompletionsForPlant(String plantId);

  Future<List<CareCompletion>> listCompletionsForTask(String taskId);
}
