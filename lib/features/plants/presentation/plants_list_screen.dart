import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/core/widgets/app_state_views.dart';
import 'package:plant_lover/core/widgets/plant_photo.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';

/// Searchable list of household plants with add, edit, and confirmed delete.
class PlantsListScreen extends ConsumerStatefulWidget {
  const PlantsListScreen({super.key});

  @override
  ConsumerState<PlantsListScreen> createState() => _PlantsListScreenState();
}

class _PlantsListScreenState extends ConsumerState<PlantsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plantsAsync = ref.watch(allPlantsProvider);
    final speciesList =
        ref.watch(allSpeciesProvider).value ?? const <Species>[];
    final speciesById = {for (final s in speciesList) s.id: s};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plants'),
        actions: [
          IconButton(
            tooltip: 'Add plant',
            onPressed: () => context.push('/plants/add'),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: plantsAsync.when(
        loading: () => const AppLoadingView(label: 'Loading your plants...'),
        error: (error, _) => AppErrorView(
          title: 'Could not load plants',
          message: error is AppError
              ? error.message
              : 'An error occurred reading your saved plants.',
          onRetry: () => ref.invalidate(allPlantsProvider),
        ),
        data: (plants) {
          if (plants.isEmpty) {
            return AppEmptyView(
              icon: Icons.yard_outlined,
              title: 'No plants yet',
              message: 'Add your first household plant to save notes, photos, and gentle care reminders.',
              actionLabel: 'Add plant',
              onAction: () => context.push('/plants/add'),
            );
          }

          final normalizedQuery = _query.trim().toLowerCase();
          final filtered = normalizedQuery.isEmpty
              ? plants
              : plants
                    .where((plant) {
                      if (plant.displayName.toLowerCase().contains(
                        normalizedQuery,
                      )) {
                        return true;
                      }
                      if (plant.location.toLowerCase().contains(
                        normalizedQuery,
                      )) {
                        return true;
                      }
                      final species = plant.speciesId != null
                          ? speciesById[plant.speciesId!]
                          : null;
                      if (species != null &&
                          species.matchesQuery(normalizedQuery)) {
                        return true;
                      }
                      return false;
                    })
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
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name, species, or location',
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
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const AppEmptyView(
                        icon: Icons.search_off,
                        title: 'No matching plants',
                        message: 'Try searching by another plant name, species, or room.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppTokens.spaceLg),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppTokens.spaceMd),
                        itemBuilder: (context, index) {
                          final plant = filtered[index];
                          final species = plant.speciesId != null
                              ? speciesById[plant.speciesId!]
                              : null;
                          return _PlantCard(
                            plant: plant,
                            speciesName:
                                species?.commonName ?? 'Species unknown',
                            onTap: () => context.push('/plants/${plant.id}'),
                            onEdit: () =>
                                context.push('/plants/${plant.id}/edit'),
                            onDelete: () => _deletePlant(context, plant),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/plants/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add plant'),
      ),
    );
  }

  Future<void> _deletePlant(BuildContext context, Plant plant) async {
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: 'Delete ${plant.displayName}?',
      message: 'This removes the plant, its care tasks, completion history, and stored photo from this device.',
    );
    if (!confirmed || !context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final warning = await ref
          .read(plantCareCoordinatorProvider)
          .deletePlant(plant.id);
      messenger?.showSnackBar(
        SnackBar(content: Text(warning ?? 'Deleted "${plant.displayName}".')),
      );
    } catch (error) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            error is AppError ? error.message : 'Could not delete plant.',
          ),
        ),
      );
    }
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({
    required this.plant,
    required this.speciesName,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Plant plant;
  final String speciesName;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          child: Row(
            children: [
              PlantPhoto(
                relativePath: plant.photoPath,
                size: 64,
                semanticLabel: '${plant.displayName} photo',
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.displayName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      speciesName,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: AppTokens.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            plant.location,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'More actions for ${plant.displayName}',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
