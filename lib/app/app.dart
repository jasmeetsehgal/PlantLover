import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/router.dart';
import 'package:plant_lover/app/theme/app_theme.dart';

/// Root Material 3 application shell for PlantLover.
class PlantLoverApp extends ConsumerStatefulWidget {
  const PlantLoverApp({super.key});

  @override
  ConsumerState<PlantLoverApp> createState() => _PlantLoverAppState();
}

class _PlantLoverAppState extends ConsumerState<PlantLoverApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(plantCareCoordinatorProvider).runStartupReconciliation(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'PlantLover',
      debugShowCheckedModeBanner: false,
      theme: buildPlantLoverTheme(),
      routerConfig: router,
    );
  }
}
