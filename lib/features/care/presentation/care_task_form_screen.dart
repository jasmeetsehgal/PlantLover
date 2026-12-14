import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/notifications/reminder_scheduler.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';

/// Create or edit a care task for a plant.
class CareTaskFormScreen extends ConsumerStatefulWidget {
  const CareTaskFormScreen({super.key, required this.plantId, this.taskId});

  final String plantId;
  final String? taskId;

  bool get isEditing => taskId != null;

  @override
  ConsumerState<CareTaskFormScreen> createState() => _CareTaskFormScreenState();
}

class _CareTaskFormScreenState extends ConsumerState<CareTaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _intervalController = TextEditingController(text: '7');

  CareTaskType _taskType = CareTaskType.watering;
  bool _isRecurring = true;
  bool _hasDueDate = true;
  DateTime _dueDateLocal = DateTime.now();
  bool _reminderEnabled = false;

  bool _loadedExisting = false;
  bool _isLoadingExisting = false;
  String? _loadError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final nowLocal = ref.read(clockProvider).nowUtc().toLocal();
    _dueDateLocal = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
    if (widget.isEditing) {
      _loadExistingTask();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _instructionsController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingTask() async {
    setState(() {
      _isLoadingExisting = true;
      _loadError = null;
    });
    try {
      final task = await ref
          .read(careTaskRepositoryProvider)
          .getTaskById(widget.taskId!);
      if (!mounted) return;
      if (task == null) {
        setState(() {
          _loadError = 'This care task could not be found.';
          _isLoadingExisting = false;
        });
        return;
      }
      _titleController.text = task.title;
      _instructionsController.text = task.instructions ?? '';
      _taskType = task.taskType;
      _isRecurring = task.isRecurring;
      if (task.intervalDays != null) {
        _intervalController.text = task.intervalDays.toString();
      }
      _hasDueDate = task.nextDueAt != null;
      if (task.nextDueAt != null) {
        final local = task.nextDueAt!.toLocal();
        _dueDateLocal = DateTime(local.year, local.month, local.day);
      }
      _reminderEnabled = task.reminderEnabled;
      _loadedExisting = true;
      setState(() => _isLoadingExisting = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error is AppError
            ? error.message
            : 'Could not load care task.';
        _isLoadingExisting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final permission =
        ref.watch(notificationPermissionProvider).value ??
        NotificationPermissionState.unavailable;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit care task' : 'Add care task'),
      ),
      body: _isLoadingExisting && !_loadedExisting
          ? const AppLoadingView(label: 'Loading care task...')
          : _loadError != null
          ? AppErrorView(
              title: 'Unable to open care task',
              message: _loadError!,
              onRetry: _loadExistingTask,
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.spaceLg),
                children: [
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: 'Task title *',
                      hintText: 'e.g. Check soil and water',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Task title is required.';
                      }
                      if (trimmed.length > 80) {
                        return 'Title must be 80 characters or fewer.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  DropdownButtonFormField<CareTaskType>(
                    initialValue: _taskType,
                    decoration: const InputDecoration(labelText: 'Task type'),
                    items: CareTaskType.values
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(type.label),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _taskType = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  TextFormField(
                    controller: _instructionsController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      labelText: 'Care instructions (optional)',
                      hintText: 'e.g. Check top 3 cm of soil before watering.',
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Repeat on a schedule'),
                          subtitle: const Text(
                            'Automatically calculate the next due date when completed.',
                          ),
                          value: _isRecurring,
                          onChanged: (value) {
                            setState(() {
                              _isRecurring = value;
                              if (value) _hasDueDate = true;
                            });
                          },
                        ),
                        if (_isRecurring) ...[
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.all(AppTokens.spaceLg),
                            child: TextFormField(
                              controller: _intervalController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Repeat every (days) *',
                                hintText: 'e.g. 7',
                              ),
                              validator: (value) {
                                if (!_isRecurring) return null;
                                final parsed = int.tryParse(
                                  value?.trim() ?? '',
                                );
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter a whole number of 1 or more days.';
                                }
                                if (parsed > 3650) {
                                  return 'Interval must be 3650 days or fewer.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('Set due date'),
                          value: _hasDueDate,
                          onChanged: _isRecurring
                              ? null
                              : (value) => setState(() => _hasDueDate = value),
                        ),
                        if (_hasDueDate) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.event_outlined),
                            title: const Text('Next due date'),
                            subtitle: Text(
                              DateFormat.yMMMEd().format(_dueDateLocal),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _pickDueDate(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  _ReminderToggleCard(
                    reminderEnabled: _reminderEnabled,
                    hasDueDate: _hasDueDate,
                    settings: settings,
                    permission: permission,
                    onChanged: (value) =>
                        setState(() => _reminderEnabled = value),
                  ),
                  const SizedBox(height: AppTokens.spaceXl),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _saveTask,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      widget.isEditing ? 'Save changes' : 'Create task',
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final nowLocal = ref.read(clockProvider).nowUtc().toLocal();
    final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDateLocal.isBefore(today) ? today : _dueDateLocal,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _dueDateLocal = picked);
    }
  }

  Future<void> _saveTask() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final settings = await ref.read(settingsRepositoryProvider).getSettings();
      final intervalDays = _isRecurring
          ? int.parse(_intervalController.text.trim())
          : null;

      DateTime? nextDueUtc;
      if (_hasDueDate) {
        final localDue = settings.remindersEnabled
            ? DateTime(
                _dueDateLocal.year,
                _dueDateLocal.month,
                _dueDateLocal.day,
                settings.reminderHour,
                settings.reminderMinute,
              )
            : DateTime(
                _dueDateLocal.year,
                _dueDateLocal.month,
                _dueDateLocal.day,
              );
        nextDueUtc = localDue.toUtc();
      }

      final draft = CareTaskDraft.validated(
        plantId: widget.plantId,
        title: _titleController.text,
        taskType: _taskType,
        instructions: _instructionsController.text,
        intervalDays: intervalDays,
        nextDueAt: nextDueUtc,
        reminderEnabled: _hasDueDate && _reminderEnabled,
      );

      final coordinator = ref.read(plantCareCoordinatorProvider);
      final outcome = widget.isEditing
          ? await coordinator.updateTask(widget.taskId!, draft)
          : await coordinator.createTask(draft);

      if (!mounted) return;
      if (outcome.warningMessage != null) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(outcome.warningMessage!)));
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not save care task.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _ReminderToggleCard extends StatelessWidget {
  const _ReminderToggleCard({
    required this.reminderEnabled,
    required this.hasDueDate,
    required this.settings,
    required this.permission,
    required this.onChanged,
  });

  final bool reminderEnabled;
  final bool hasDueDate;
  final AppSettings settings;
  final NotificationPermissionState permission;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final canSchedule =
        settings.remindersEnabled &&
        permission == NotificationPermissionState.granted &&
        hasDueDate;

    String subtitle;
    if (!hasDueDate) {
      subtitle = 'Add a due date to enable a reminder for this task.';
    } else if (!settings.remindersEnabled) {
      subtitle = 'Global reminders are off in Settings. Turn them on in Settings to receive notifications; you can still use this task without reminders.';
    } else if (permission != NotificationPermissionState.granted) {
      subtitle = 'Notification permission is not granted. Enable notifications in Settings to receive alerts; this task remains fully usable.';
    } else {
      subtitle = 'Notify at your preferred local reminder time when due.';
    }

    return Card(
      child: SwitchListTile(
        title: const Text('Task reminder'),
        subtitle: Text(subtitle),
        value: canSchedule ? reminderEnabled : false,
        onChanged: canSchedule ? onChanged : null,
      ),
    );
  }
}
