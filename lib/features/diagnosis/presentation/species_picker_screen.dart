import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';

/// Result returned when picking a species or explicitly choosing unknown.
final class SpeciesPickerResult {
  const SpeciesPickerResult.known(Species this.species) : isUnknown = false;
  const SpeciesPickerResult.unknown() : species = null, isUnknown = true;

  final Species? species;
  final bool isUnknown;
}

/// Searchable bundled species catalogue with explicit unknown option.
class SpeciesPickerScreen extends ConsumerStatefulWidget {
  const SpeciesPickerScreen({super.key, this.initialSpeciesId});

  final String? initialSpeciesId;

  @override
  ConsumerState<SpeciesPickerScreen> createState() =>
      _SpeciesPickerScreenState();
}

class _SpeciesPickerScreenState extends ConsumerState<SpeciesPickerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speciesAsync = ref.watch(allSpeciesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select species')),
      body: speciesAsync.when(
        loading: () => const AppLoadingView(label: 'Loading plant guide...'),
        error: (error, _) {
          final message = error is AppError
              ? error.message
              : 'Could not load the bundled plant catalogue.';
          return AppErrorView(
            title: 'Plant catalogue unavailable',
            message: message,
            onRetry: () => ref.invalidate(allSpeciesProvider),
          );
        },
        data: (allSpecies) {
          final filtered = _query.trim().isEmpty
              ? allSpecies
              : allSpecies
                    .where((s) => s.matchesQuery(_query))
                    .toList(growable: false);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spaceLg,
                  AppTokens.spaceSm,
                  AppTokens.spaceLg,
                  AppTokens.spaceSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search common, scientific, or alias name',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                    Card(
                      color: AppTokens.surfaceMuted,
                      child: ListTile(
                        leading: const Icon(
                          Icons.help_outline,
                          color: AppTokens.forestPrimary,
                        ),
                        title: const Text("I don't know"),
                        subtitle: const Text(
                          'Save without a species and add custom tasks anytime.',
                        ),
                        trailing: widget.initialSpeciesId == null
                            ? const Icon(
                                Icons.check_circle,
                                color: AppTokens.forestPrimary,
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () =>
                            Navigator.of(context)
                                .pop(const SpeciesPickerResult.unknown()),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const AppEmptyView(
                        icon: Icons.search_off,
                        title: 'No matching species',
                        message: 'Try another name or choose "I don\'t know" above to save this plant without a species.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppTokens.spaceLg),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppTokens.spaceMd),
                        itemBuilder: (context, index) {
                          final species = filtered[index];
                          final isSelected =
                              species.id == widget.initialSpeciesId;
                          return _SpeciesCard(
                            species: species,
                            isSelected: isSelected,
                            onTap: () => _showSpeciesPreview(context, species),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showSpeciesPreview(
    BuildContext context,
    Species species,
  ) async {
    final chosen = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _SpeciesDetailSheet(species: species),
    );
    if (chosen == true && context.mounted) {
      Navigator.of(context).pop(SpeciesPickerResult.known(species));
    }
  }
}

class _SpeciesCard extends StatelessWidget {
  const _SpeciesCard({
    required this.species,
    required this.isSelected,
    required this.onTap,
  });

  final Species species;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTokens.sageContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: AppTokens.forestPrimary,
                ),
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      species.commonName,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (species.scientificName != null)
                      Text(
                        species.scientificName!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    if (species.aliases.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Also known as: ${species.aliases.join(', ')}',
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.spaceSm),
              if (isSelected)
                const Icon(Icons.check_circle, color: AppTokens.forestPrimary)
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpeciesDetailSheet extends StatelessWidget {
  const _SpeciesDetailSheet({required this.species});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                controller: scrollController,
                children: [
                  Text(
                    species.commonName,
                    style: theme.textTheme.headlineSmall,
                  ),
                  if (species.scientificName != null)
                    Text(
                      species.scientificName!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: AppTokens.textSecondary,
                      ),
                    ),
                  const SizedBox(height: AppTokens.spaceMd),
                  Text(species.shortDescription),
                  const SizedBox(height: AppTokens.spaceLg),
                  _GuidanceRow(
                    icon: Icons.wb_sunny_outlined,
                    label: 'Light',
                    text: species.lightGuidance,
                  ),
                  _GuidanceRow(
                    icon: Icons.water_drop_outlined,
                    label: 'Watering',
                    text: species.wateringGuidance,
                  ),
                  _GuidanceRow(
                    icon: Icons.spa_outlined,
                    label: 'Feeding',
                    text: species.feedingGuidance,
                  ),
                  if (species.defaultTasks.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.spaceMd),
                    Text(
                      'Suggested starting tasks',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                    for (final task in species.defaultTasks)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTokens.spaceSm,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppTokens.forestPrimary,
                            ),
                            const SizedBox(width: AppTokens.spaceSm),
                            Expanded(
                              child: Text(
                                task.intervalDays != null
                                    ? '${task.title} (every ${task.intervalDays} days)'
                                    : task.title,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: AppTokens.spaceMd),
                  Container(
                    padding: const EdgeInsets.all(AppTokens.spaceMd),
                    decoration: BoxDecoration(
                      color: AppTokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                    ),
                    child: Text(
                      'General care guidance only—not a guaranteed diagnosis. Please adjust watering and light to your indoor conditions and pot drainage.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Select ${species.commonName}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidanceRow extends StatelessWidget {
  const _GuidanceRow({
    required this.icon,
    required this.label,
    required this.text,
  });

  final IconData icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spaceMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTokens.forestPrimary),
          const SizedBox(width: AppTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
