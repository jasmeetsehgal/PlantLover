import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/notifications/reminder_scheduler.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';

/// Opt-in reminder settings, permission status, about info, and privacy notice.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final permissionAsync = ref.watch(notificationPermissionProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const AppLoadingView(label: 'Loading settings...'),
        error: (error, _) => AppErrorView(
          title: 'Could not load settings',
          message: error is AppError
              ? error.message
              : 'An error occurred reading settings.',
          onRetry: () => ref.invalidate(appSettingsProvider),
        ),
        data: (settings) {
          final permission =
              permissionAsync.value ?? NotificationPermissionState.unavailable;
          final aiConfig = ref.watch(aiConfigProvider).value;

          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              Text(
                'AI plant scanning (BYOK)',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppTokens.spaceSm),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.auto_awesome_outlined,
                    color: AppTokens.forestPrimary,
                  ),
                  title: const Text('AI provider & API key'),
                  subtitle: Text(
                    aiConfig != null
                        ? '${aiConfig.format.label} • ${aiConfig.model}\nKey: ${aiConfig.maskedApiKey}'
                        : 'Not configured. Add your OpenAI/ChatGPT, Google Gemini, Anthropic, or custom endpoint.',
                  ),
                  isThreeLine: aiConfig != null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/ai'),
                ),
              ),
              const SizedBox(height: AppTokens.spaceXl),
              Text('Reminders', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppTokens.spaceSm),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Enable care reminders'),
                      subtitle: const Text(
                        'Off by default. Receive a local reminder when tasks with reminders enabled are due.',
                      ),
                      value: settings.remindersEnabled,
                      onChanged: _isSaving
                          ? null
                          : (enabled) => _toggleReminders(settings, enabled),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule),
                      title: const Text('Preferred reminder time'),
                      subtitle: Text(
                        _formatTime(
                          context,
                          settings.reminderHour,
                          settings.reminderMinute,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _isSaving
                          ? null
                          : () => _pickReminderTime(context, settings),
                    ),
                    const Divider(height: 1),
                    _PermissionStatusTile(
                      permission: permission,
                      onOpenSystemSettings: () async {
                        await ref
                            .read(reminderSchedulerProvider)
                            .openSystemNotificationSettings();
                        ref.invalidate(notificationPermissionProvider);
                      },
                      onRefresh: () =>
                          ref.invalidate(notificationPermissionProvider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.spaceXl),
              Text('Photo storage', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppTokens.spaceSm),
              _StorageManagementCard(settings: settings),
              const SizedBox(height: AppTokens.spaceXl),
              Text('About & privacy', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppTokens.spaceSm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const PlantLoverLogo(
                            size: 46,
                            borderRadius: AppTokens.radiusMd,
                          ),
                          const SizedBox(width: AppTokens.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PlantLover',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Version 1.0.0 • Owner: DigiKnowHow (https://digiknowhow.com.au/)',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      const Text(
                        'Built for plant lovers to manage their plants, add custom maintenance tasks, schedule recurring care reminders, and track health photo progress.\n\n'
                        'Published by DigiKnowHow (https://digiknowhow.com.au/). PlantLover stores your plants, maintenance tasks, completion history, and photos locally on your device. If you choose to configure an AI provider key, photos and prompts are sent only to your chosen endpoint when you tap Analyze or Scan.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatTime(BuildContext context, int hour, int minute) {
    final tod = TimeOfDay(hour: hour, minute: minute);
    return MaterialLocalizations.of(context).formatTimeOfDay(tod);
  }

  Future<void> _toggleReminders(AppSettings current, bool enable) async {
    if (!enable) {
      await _saveSettings(current.copyWith(remindersEnabled: false));
      return;
    }

    final scheduler = ref.read(reminderSchedulerProvider);
    var permission = await scheduler.checkPermissionStatus();
    if (permission == NotificationPermissionState.denied) {
      if (!mounted) return;
      final shouldRequest = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Allow local reminders?'),
          content: const Text(
            'PlantLover sends optional local notifications when your scheduled plant care is due. If you prefer not to allow notifications, you can still track all plants and tasks in the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (shouldRequest != true) return;
      try {
        permission = await scheduler.requestPermission();
      } catch (error) {
        if (mounted) {
          _showMessage(
            error is AppError
                ? error.message
                : 'Could not request notification permission.',
          );
        }
        return;
      } finally {
        ref.invalidate(notificationPermissionProvider);
      }
    }

    if (permission != NotificationPermissionState.granted) {
      if (mounted) {
        _showMessage(
          permission == NotificationPermissionState.unavailable
              ? 'Local notifications are unavailable on this device, so reminders remain off.'
              : 'Notification permission is denied. You can enable it in system settings anytime.',
        );
      }
      return;
    }

    await _saveSettings(current.copyWith(remindersEnabled: true));
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    AppSettings current,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current.reminderHour,
        minute: current.reminderMinute,
      ),
    );
    if (picked == null) return;
    await _saveSettings(
      current.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _saveSettings(AppSettings updated) async {
    setState(() => _isSaving = true);
    try {
      final warning = await ref
          .read(plantCareCoordinatorProvider)
          .updateSettingsAndReconcile(updated);
      if (warning != null && mounted) {
        _showMessage(warning);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          error is AppError ? error.message : 'Could not save settings.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PermissionStatusTile extends StatelessWidget {
  const _PermissionStatusTile({
    required this.permission,
    required this.onOpenSystemSettings,
    required this.onRefresh,
  });

  final NotificationPermissionState permission;
  final VoidCallback onOpenSystemSettings;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final (label, icon, showSettingsButton) = switch (permission) {
      NotificationPermissionState.granted => (
        'Notification permission granted',
        Icons.notifications_active_outlined,
        false,
      ),
      NotificationPermissionState.denied => (
        'Notification permission not granted yet',
        Icons.notifications_off_outlined,
        true,
      ),
      NotificationPermissionState.permanentlyDenied => (
        'Notification permission denied in system settings',
        Icons.notifications_off_outlined,
        true,
      ),
      NotificationPermissionState.unavailable => (
        'Notifications unavailable in this environment',
        Icons.info_outline,
        false,
      ),
    };

    return ListTile(
      leading: Icon(icon),
      title: const Text('Notification permission'),
      subtitle: Text(label),
      trailing: showSettingsButton
          ? TextButton(
              onPressed: onOpenSystemSettings,
              child: const Text('System settings'),
            )
          : IconButton(
              tooltip: 'Refresh permission status',
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
            ),
    );
  }
}

class _StorageManagementCard extends ConsumerStatefulWidget {
  const _StorageManagementCard({required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<_StorageManagementCard> createState() =>
      _StorageManagementCardState();
}

class _StorageManagementCardState
    extends ConsumerState<_StorageManagementCard> {
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final usageAsync = ref.watch(storageUsageProvider);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: usageAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => Text(
            error is AppError
                ? error.message
                : 'Could not calculate photo storage.',
          ),
          data: (usage) {
            final activeLabel = StorageUsageSummary.formatBytes(
              usage.activeBytes,
            );
            final archivedLabel = StorageUsageSummary.formatBytes(
              usage.archivedBytes,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.sd_storage_outlined,
                      color: AppTokens.forestPrimary,
                    ),
                    const SizedBox(width: AppTokens.spaceSm),
                    Expanded(
                      child: Text(
                        '$activeLabel / ${usage.limitMb} MB active (${usage.activePhotoCount} photos)',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceSm),
                LinearProgressIndicator(
                  value: usage.usageFraction,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  'Archived: $archivedLabel (${usage.archivedPhotoCount} photos). Starts at 500 MB; increase, archive, or clear photos anytime.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Wrap(
                  spacing: AppTokens.spaceSm,
                  runSpacing: AppTokens.spaceSm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isBusy
                          ? null
                          : () => _changeLimitDialog(usage.limitMb),
                      icon: const Icon(Icons.tune_outlined),
                      label: const Text('Change limit'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : _archiveOlder,
                      icon: const Icon(Icons.archive_outlined),
                      label: const Text('Archive older'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : _clearOlderActive,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: const Text('Clear older'),
                    ),
                    if (usage.archivedPhotoCount > 0)
                      TextButton.icon(
                        onPressed: _isBusy ? null : _clearArchived,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppTokens.errorColor,
                        ),
                        label: const Text(
                          'Clear archived',
                          style: TextStyle(color: AppTokens.errorColor),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _changeLimitDialog(int currentMb) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final controller = TextEditingController(text: currentMb.toString());
    final selectedMb = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Photo storage limit (MB)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Limit in MB (50–100,000)',
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Wrap(
              spacing: AppTokens.spaceSm,
              children: [
                for (final preset in [500, 1000, 2000])
                  ActionChip(
                    label: Text('$preset MB'),
                    onPressed: () => controller.text = preset.toString(),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              if (parsed == null || parsed < 50 || parsed > 100000) return;
              Navigator.of(dialogContext).pop(parsed);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (selectedMb == null || !mounted) return;

    setState(() => _isBusy = true);
    try {
      await ref
          .read(plantCareCoordinatorProvider)
          .increaseStorageLimitMb(selectedMb);
      messenger?.showSnackBar(
        SnackBar(
          content: Text('Photo storage limit updated to $selectedMb MB.'),
        ),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError
                ? error.message
                : 'Could not update storage limit.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _archiveOlder() async {
    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final count = await ref
          .read(plantCareCoordinatorProvider)
          .archiveOlderPhotos(keepLatestPerPlant: 1);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'Only the latest photo per plant is active; nothing older to archive.'
                : 'Archived $count older ${count == 1 ? 'photo' : 'photos'}.',
          ),
        ),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not archive photos.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _clearOlderActive() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Clear older active photos?',
      message: 'Permanently delete older active photos (keeping the newest active photo per plant)? Plants, care tasks, and notes stay intact.',
      confirmLabel: 'Clear older',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isBusy = true);
    try {
      final count = await ref
          .read(plantCareCoordinatorProvider)
          .clearOlderActivePhotos(keepLatestPerPlant: 1);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'No older active photos to clear.'
                : 'Cleared $count older ${count == 1 ? 'photo' : 'photos'}.',
          ),
        ),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not clear photos.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _clearArchived() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Clear all archived photos?',
      message: 'Permanently delete all archived photo files from device storage? Plant records and care notes remain intact.',
      confirmLabel: 'Clear archived',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isBusy = true);
    try {
      final count = await ref
          .read(plantCareCoordinatorProvider)
          .clearArchivedPhotos();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            'Cleared $count archived ${count == 1 ? 'photo' : 'photos'}.',
          ),
        ),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError
                ? error.message
                : 'Could not clear archived photos.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
