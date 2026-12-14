import 'package:drift/drift.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:uuid/uuid.dart';

/// Drift-backed implementation of [CareTaskRepository].
final class DriftCareTaskRepository implements CareTaskRepository {
  DriftCareTaskRepository({
    required AppDatabase database,
    Clock? clock,
    Uuid? uuid,
  }) : _db = database,
       _clock = clock ?? const SystemClock(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  CareTask _mapTask(CareTaskRow row) {
    return CareTask(
      id: row.id,
      plantId: row.plantId,
      title: row.title,
      taskType: CareTaskType.fromStorageKey(row.taskType),
      instructions: row.instructions,
      intervalDays: row.intervalDays,
      nextDueAt: row.nextDueAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.nextDueAt!, isUtc: true),
      reminderEnabled: row.reminderEnabled,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
    );
  }

  CareCompletion _mapCompletion(CareCompletionRow row) {
    return CareCompletion(
      id: row.id,
      taskId: row.taskId,
      completedAt: DateTime.fromMillisecondsSinceEpoch(
        row.completedAt,
        isUtc: true,
      ),
      note: row.note,
    );
  }

  @override
  Stream<List<CareTask>> observeAllTasks() {
    final query = _db.select(_db.careTasks)
      ..orderBy([
        (t) => OrderingTerm(expression: t.nextDueAt),
        (t) => OrderingTerm(expression: t.title.lower()),
      ]);
    return query.watch().map(
      (rows) => rows.map(_mapTask).toList(growable: false),
    );
  }

  @override
  Stream<List<CareTask>> observeTasksForPlant(String plantId) {
    final query = _db.select(_db.careTasks)
      ..where((t) => t.plantId.equals(plantId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.nextDueAt),
        (t) => OrderingTerm(expression: t.title.lower()),
      ]);
    return query.watch().map(
      (rows) => rows.map(_mapTask).toList(growable: false),
    );
  }

  @override
  Future<CareTask?> getTaskById(String taskId) async {
    try {
      final row = await (_db.select(
        _db.careTasks,
      )..where((t) => t.id.equals(taskId))).getSingleOrNull();
      return row == null ? null : _mapTask(row);
    } catch (error) {
      throw DatabaseError('Could not load care task.', cause: error);
    }
  }

  @override
  Future<List<CareTask>> listAllTasks() async {
    try {
      final rows = await _db.select(_db.careTasks).get();
      return rows.map(_mapTask).toList(growable: false);
    } catch (error) {
      throw DatabaseError('Could not load care tasks.', cause: error);
    }
  }

  @override
  Future<CareTask> createTask(CareTaskDraft draft) async {
    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;
    final id = _uuid.v4();

    try {
      await _db
          .into(_db.careTasks)
          .insert(
            CareTasksCompanion.insert(
              id: id,
              plantId: draft.plantId,
              title: draft.title,
              taskType: draft.taskType.storageKey,
              instructions: Value(draft.instructions),
              intervalDays: Value(draft.intervalDays),
              nextDueAt: Value(draft.nextDueAt?.utcEpochMillis),
              reminderEnabled: Value(draft.reminderEnabled),
              createdAt: nowMillis,
              updatedAt: nowMillis,
            ),
          );
      return CareTask(
        id: id,
        plantId: draft.plantId,
        title: draft.title,
        taskType: draft.taskType,
        instructions: draft.instructions,
        intervalDays: draft.intervalDays,
        nextDueAt: draft.nextDueAt,
        reminderEnabled: draft.reminderEnabled,
        createdAt: now,
        updatedAt: now,
      );
    } catch (error) {
      throw DatabaseError('Could not save the care task.', cause: error);
    }
  }

  @override
  Future<CareTask> updateTask(String taskId, CareTaskDraft draft) async {
    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;

    try {
      final existing = await getTaskById(taskId);
      if (existing == null) {
        throw const NotFoundError('Care task was not found.');
      }

      await (_db.update(
        _db.careTasks,
      )..where((t) => t.id.equals(taskId))).write(
        CareTasksCompanion(
          title: Value(draft.title),
          taskType: Value(draft.taskType.storageKey),
          instructions: Value(draft.instructions),
          intervalDays: Value(draft.intervalDays),
          nextDueAt: Value(draft.nextDueAt?.utcEpochMillis),
          reminderEnabled: Value(draft.reminderEnabled),
          updatedAt: Value(nowMillis),
        ),
      );

      return CareTask(
        id: taskId,
        plantId: existing.plantId,
        title: draft.title,
        taskType: draft.taskType,
        instructions: draft.instructions,
        intervalDays: draft.intervalDays,
        nextDueAt: draft.nextDueAt,
        reminderEnabled: draft.reminderEnabled,
        createdAt: existing.createdAt,
        updatedAt: now,
      );
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not update the care task.', cause: error);
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      final deleted = await (_db.delete(
        _db.careTasks,
      )..where((t) => t.id.equals(taskId))).go();
      if (deleted == 0) {
        throw const NotFoundError('Care task was not found.');
      }
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not delete the care task.', cause: error);
    }
  }

  @override
  Future<CompleteTaskResult> completeTask({
    required String taskId,
    String? note,
  }) async {
    final normalizedNote = validateCompletionNote(note);
    final now = _clock.nowUtc();
    final nowMillis = now.utcEpochMillis;
    final completionId = _uuid.v4();

    try {
      return await _db.transaction(() async {
        final existingRow = await (_db.select(
          _db.careTasks,
        )..where((t) => t.id.equals(taskId))).getSingleOrNull();
        if (existingRow == null) {
          throw const NotFoundError('Care task was not found.');
        }

        final existingTask = _mapTask(existingRow);
        final nextDue = calculateNextDueAtOnCompletion(
          completedAtUtc: now,
          intervalDays: existingTask.intervalDays,
        );

        await _db
            .into(_db.careCompletions)
            .insert(
              CareCompletionsCompanion.insert(
                id: completionId,
                taskId: taskId,
                completedAt: nowMillis,
                note: Value(normalizedNote),
              ),
            );

        await (_db.update(
          _db.careTasks,
        )..where((t) => t.id.equals(taskId))).write(
          CareTasksCompanion(
            nextDueAt: Value(nextDue?.utcEpochMillis),
            updatedAt: Value(nowMillis),
          ),
        );

        final updatedTask = CareTask(
          id: existingTask.id,
          plantId: existingTask.plantId,
          title: existingTask.title,
          taskType: existingTask.taskType,
          instructions: existingTask.instructions,
          intervalDays: existingTask.intervalDays,
          nextDueAt: nextDue,
          reminderEnabled: existingTask.reminderEnabled,
          createdAt: existingTask.createdAt,
          updatedAt: now,
        );

        final completion = CareCompletion(
          id: completionId,
          taskId: taskId,
          completedAt: now,
          note: normalizedNote,
        );

        return CompleteTaskResult(
          completion: completion,
          updatedTask: updatedTask,
        );
      });
    } on AppError {
      rethrow;
    } catch (error) {
      throw DatabaseError('Could not record care completion.', cause: error);
    }
  }

  @override
  Stream<List<CareCompletion>> observeCompletionsForPlant(String plantId) {
    final query =
        _db.select(_db.careCompletions).join([
            innerJoin(
              _db.careTasks,
              _db.careTasks.id.equalsExp(_db.careCompletions.taskId),
            ),
          ])
          ..where(_db.careTasks.plantId.equals(plantId))
          ..orderBy([OrderingTerm.desc(_db.careCompletions.completedAt)]);

    return query.watch().map(
      (rows) => rows
          .map((row) => _mapCompletion(row.readTable(_db.careCompletions)))
          .toList(growable: false),
    );
  }

  @override
  Future<List<CareCompletion>> listCompletionsForTask(String taskId) async {
    try {
      final query = _db.select(_db.careCompletions)
        ..where((t) => t.taskId.equals(taskId))
        ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]);
      final rows = await query.get();
      return rows.map(_mapCompletion).toList(growable: false);
    } catch (error) {
      throw DatabaseError('Could not load completion history.', cause: error);
    }
  }
}
