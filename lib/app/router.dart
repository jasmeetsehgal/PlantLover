import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:plant_lover/features/achievements/presentation/achievements_screen.dart';
import 'package:plant_lover/features/ai/presentation/ai_settings_screen.dart';
import 'package:plant_lover/features/care/presentation/care_task_form_screen.dart';
import 'package:plant_lover/features/dashboard/presentation/today_screen.dart';
import 'package:plant_lover/features/diagnosis/presentation/species_picker_screen.dart';
import 'package:plant_lover/features/plants/presentation/plant_detail_screen.dart';
import 'package:plant_lover/features/plants/presentation/plant_form_screen.dart';
import 'package:plant_lover/features/plants/presentation/plants_list_screen.dart';
import 'package:plant_lover/features/settings/presentation/settings_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return createAppRouter();
});

GoRouter createAppRouter({String initialLocation = '/today'}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plants',
                builder: (context, state) => const PlantsListScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const PlantFormScreen(),
                  ),
                  GoRoute(
                    path: ':plantId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => PlantDetailScreen(
                      plantId: state.pathParameters['plantId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => PlantFormScreen(
                          plantId: state.pathParameters['plantId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'tasks/add',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => CareTaskFormScreen(
                          plantId: state.pathParameters['plantId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'tasks/:taskId/edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => CareTaskFormScreen(
                          plantId: state.pathParameters['plantId']!,
                          taskId: state.pathParameters['taskId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/achievements',
                builder: (context, state) => const AchievementsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'ai',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const AiSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/species-picker',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            SpeciesPickerScreen(initialSpeciesId: state.extra as String?),
      ),
    ],
  );
}

class _MainNavigationShell extends StatelessWidget {
  const _MainNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.yard_outlined),
            selectedIcon: Icon(Icons.yard),
            label: 'Plants',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Achievements',
          ),
        ],
      ),
    );
  }
}
