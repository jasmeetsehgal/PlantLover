import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/plants/domain/plant_photo_entry.dart';

/// Prompts the user to resolve a full photo storage quota via Increase, Archive,
/// or Clear actions. Returns true if the user updated storage and wants to retry.
Future<bool> showStorageLimitDialog(
  BuildContext context,
  WidgetRef ref, {
  required StorageLimitExceededError error,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => _StorageLimitDialog(error: error),
  );
  return result ?? false;
}

class _StorageLimitDialog extends ConsumerStatefulWidget {
  const _StorageLimitDialog({required this.error});

  final StorageLimitExceededError error;

  @override
  ConsumerState<_StorageLimitDialog> createState() =>
      _StorageLimitDialogState();
}

class _StorageLimitDialogState extends ConsumerState<_StorageLimitDialog> {
  bool _isBusy = false;
  String? _feedback;

  @override
  Widget build(BuildContext context) {
    final currentLimitMb = (widget.error.limitBytes / (1024 * 1024)).round();
    final usedLabel = StorageUsageSummary.formatBytes(widget.error.activeBytes);
    final incomingLabel = StorageUsageSummary.formatBytes(
      widget.error.incomingBytes,
    );

    return AlertDialog(
      title: const Text('Photo storage limit reached'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Active photos use $usedLabel of your $currentLimitMb MB limit. This photo ($incomingLabel) exceeds the limit.',
          ),
          const SizedBox(height: AppTokens.spaceMd),
          const Text(
            'Choose how you would like to manage local photo storage:',
          ),
          if (_feedback != null) ...[
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              _feedback!,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppTokens.errorColor),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isBusy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        OutlinedButton(
          onPressed: _isBusy ? null : _archiveOlder,
          child: const Text('Archive older'),
        ),
        OutlinedButton(
          onPressed: _isBusy ? null : _clearOlder,
          child: const Text('Clear older'),
        ),
        FilledButton(
          onPressed: _isBusy
              ? null
              : () => _increaseLimit(currentLimitMb + 500),
          child: const Text('Increase (+500 MB)'),
        ),
      ],
    );
  }

  Future<void> _increaseLimit(int newLimitMb) async {
    setState(() {
      _isBusy = true;
      _feedback = null;
    });
    try {
      await ref
          .read(plantCareCoordinatorProvider)
          .increaseStorageLimitMb(newLimitMb);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _feedback = error is AppError
            ? error.message
            : 'Could not update limit.';
      });
    }
  }

  Future<void> _archiveOlder() async {
    setState(() {
      _isBusy = true;
      _feedback = null;
    });
    try {
      final count = await ref
          .read(plantCareCoordinatorProvider)
          .archiveOlderPhotos(keepLatestPerPlant: 1);
      if (!mounted) return;
      if (count == 0) {
        setState(() {
          _isBusy = false;
          _feedback = 'No older photos to archive (only the newest photo per plant is active). Try increasing the limit or clearing photos.';
        });
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _feedback = error is AppError
            ? error.message
            : 'Could not archive photos.';
      });
    }
  }

  Future<void> _clearOlder() async {
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Clear older photos?',
      message: 'Permanently delete older active photos (keeping the newest photo per plant)? Plant records, tasks, and notes stay intact.',
      confirmLabel: 'Clear older',
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _isBusy = true;
      _feedback = null;
    });
    try {
      final count = await ref
          .read(plantCareCoordinatorProvider)
          .clearOlderActivePhotos(keepLatestPerPlant: 1);
      if (!mounted) return;
      if (count == 0) {
        setState(() {
          _isBusy = false;
          _feedback = 'No older photos to clear. Try increasing the storage limit instead.';
        });
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _feedback = error is AppError
            ? error.message
            : 'Could not clear photos.';
      });
    }
  }
}
