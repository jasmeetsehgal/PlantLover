import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:plant_lover/app/app.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/core/database/app_database.dart';
import 'package:plant_lover/core/notifications/reminder_scheduler.dart';
import 'package:plant_lover/core/storage/photo_picker.dart';
import 'package:plant_lover/core/storage/photo_storage.dart';
import 'package:plant_lover/core/time/clock.dart';
import 'package:plant_lover/features/ai/domain/ai_config.dart';
import 'package:plant_lover/features/ai/presentation/ai_analysis_sheet.dart';
import 'package:plant_lover/features/ai/presentation/ai_settings_screen.dart';
import 'package:plant_lover/features/care/domain/care_task.dart';
import 'package:plant_lover/features/diagnosis/data/bundled_species_repository.dart';
import 'package:plant_lover/features/diagnosis/domain/species.dart';
import 'package:plant_lover/features/diagnosis/presentation/species_picker_screen.dart';
import 'package:plant_lover/features/plants/domain/plant.dart';
import 'package:plant_lover/features/plants/presentation/plant_detail_screen.dart';
import 'package:plant_lover/features/plants/presentation/plant_form_screen.dart';
import 'package:plant_lover/features/settings/domain/app_settings.dart';
import 'package:plant_lover/features/settings/presentation/settings_screen.dart';

class _LocalSpeciesAssetBundle extends CachingAssetBundle {
  _LocalSpeciesAssetBundle(this.speciesJson);

  final String speciesJson;

  @override
  Future<ByteData> load(String key) async {
    final bytes = Uint8List.fromList(speciesJson.codeUnits);
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == 'assets/species.json') return speciesJson;
    throw StateError('Unexpected asset key: $key');
  }
}

class _FakePhotoPicker implements PhotoPicker {
  _FakePhotoPicker({this.nextPath});

  String? nextPath;

  @override
  Future<String?> pickImage(PhotoSourceKind source) async => nextPath;
}

class _FakeReminderScheduler implements ReminderScheduler {
  NotificationPermissionState permissionState =
      NotificationPermissionState.denied;
  final List<String> scheduledTaskIds = [];
  final List<String> cancelledTaskIds = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionState> checkPermissionStatus() async =>
      permissionState;

  @override
  Future<NotificationPermissionState> requestPermission() async =>
      permissionState;

  @override
  Future<bool> openSystemNotificationSettings() async => true;

  @override
  Future<void> reconcileAll({
    required AppSettings settings,
    required List<CareTask> tasks,
    required Map<String, Plant> plantsById,
    required DateTime nowUtc,
  }) async {}

  @override
  Future<void> syncTaskReminder({
    required CareTask task,
    required Plant? plant,
    required AppSettings settings,
    required DateTime nowUtc,
  }) async {
    if (settings.remindersEnabled && task.reminderEnabled) {
      scheduledTaskIds.add(task.id);
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> cancelPlantReminders(Iterable<String> taskIds) async {
    cancelledTaskIds.addAll(taskIds);
  }
}

class _InMemoryAiConfigRepository implements AiConfigRepository {
  AiProviderConfig? saved;

  @override
  Future<void> clearConfig() async {
    saved = null;
  }

  @override
  Future<AiProviderConfig?> loadConfig() async => saved;

  @override
  Future<void> saveConfig(AiProviderConfig config) async {
    saved = config;
  }
}

class _FakePlantAiAnalyzer implements PlantAiAnalyzer {
  int callCount = 0;
  AiProviderConfig? lastConfig;
  String? lastPlantName;
  String? lastPlantSpecies;
  String? lastPlantLocation;
  String? lastPlantNotes;
  String? lastUserQuestion;
  String? lastPreviousContext;

  @override
  Future<String> testConnection(AiProviderConfig config) async {
    lastConfig = config;
    return 'Connected to ${config.model} successfully.';
  }

  @override
  Future<AiPlantAnalysis> analyzePlantPhoto({
    required AiProviderConfig config,
    required Uint8List imageBytes,
    required String mimeType,
    required List<Species> bundledCatalogue,
    String? plantName,
    String? plantSpecies,
    String? plantLocation,
    String? plantNotes,
    String? userQuestion,
    String? previousAnalysisContext,
  }) async {
    callCount++;
    lastConfig = config;
    lastPlantName = plantName;
    lastPlantSpecies = plantSpecies;
    lastPlantLocation = plantLocation;
    lastPlantNotes = plantNotes;
    lastUserQuestion = userQuestion;
    lastPreviousContext = previousAnalysisContext;
    return AiPlantAnalysis(
      identifiedName: 'Monstera Deliciosa',
      scientificName: 'Monstera deliciosa',
      matchedSpeciesId: 'monstera_deliciosa',
      confidence: AiConfidence.high,
      healthSummary: previousAnalysisContext == null
          ? 'Healthy foliage with even green color.'
          : 'New leaf growth observed since last check.',
      possibleIssues: const [],
      lightGuidance: 'Bright indirect indoor light.',
      wateringGuidance: 'Water when top 3-5 cm of soil feels dry.',
      careSuggestions: const ['Keep away from harsh midday sun.'],
      modelUsed: config.model,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tempDir;
  late String realSpeciesJson;

  setUpAll(() {
    realSpeciesJson = File('assets/species.json').readAsStringSync();
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('plantlover_widget_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildHarness({
    required File dbFile,
    required FixedClock clock,
    required _FakePhotoPicker photoPicker,
    required _FakeReminderScheduler scheduler,
    _InMemoryAiConfigRepository? aiConfigRepo,
    _FakePlantAiAnalyzer? aiAnalyzer,
  }) {
    final db = AppDatabase.forTesting(NativeDatabase(dbFile));
    final storage = AppPrivatePhotoStorage(
      rootDirectoryProvider: () async => tempDir,
    );
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
        photoStorageProvider.overrideWithValue(storage),
        photoPickerProvider.overrideWithValue(photoPicker),
        diagnosisServiceProvider.overrideWithValue(
          BundledSpeciesRepository(
            assetBundle: _LocalSpeciesAssetBundle(realSpeciesJson),
          ),
        ),
        aiConfigRepositoryProvider.overrideWithValue(
          aiConfigRepo ?? _InMemoryAiConfigRepository(),
        ),
        plantAiAnalyzerProvider.overrideWithValue(
          aiAnalyzer ?? _FakePlantAiAnalyzer(),
        ),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(clock),
      ],
      child: const PlantLoverApp(),
    );
  }

  Future<void> pumpReal(WidgetTester tester, [int steps = 3]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> pumpUntilFound(
    WidgetTester tester,
    Finder finder, {
    int maxAttempts = 120,
  }) async {
    for (var i = 0; i < maxAttempts; i++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> disposeHarness(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.pump();
    await pumpReal(tester, 1);
  }

  // Minimal valid 1x1 transparent PNG
  const onePixelPng = <int>[
    137,
    80,
    78,
    71,
    13,
    10,
    26,
    10,
    0,
    0,
    0,
    13,
    73,
    72,
    68,
    82,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    1,
    8,
    6,
    0,
    0,
    0,
    31,
    21,
    196,
    137,
    0,
    0,
    0,
    13,
    73,
    68,
    65,
    84,
    120,
    156,
    99,
    0,
    1,
    0,
    0,
    5,
    0,
    1,
    13,
    10,
    45,
    180,
    0,
    0,
    0,
    0,
    73,
    69,
    78,
    68,
    174,
    66,
    96,
    130,
  ];

  testWidgets(
    'navigates all tabs and Settings on a small phone without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final dbFile = File(p.join(tempDir.path, 'nav.sqlite'));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.2)),
          child: buildHarness(
            dbFile: dbFile,
            clock: FixedClock(DateTime.utc(2026, 6, 10, 9)),
            photoPicker: _FakePhotoPicker(),
            scheduler: _FakeReminderScheduler(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome to PlantLover'), findsOneWidget);

      await tester.tap(find.text('Plants'));
      await tester.pumpAndSettle();
      expect(find.text('No plants yet'), findsOneWidget);

      await tester.tap(find.text('Achievements'));
      await tester.pumpAndSettle();
      expect(find.text('First plant'), findsOneWidget);
      expect(find.text('0 of 5 unlocked'), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Enable care reminders'), findsOneWidget);

      await disposeHarness(tester);
    },
  );

  testWidgets(
    'adds known-species plant with generated tasks, completes task, survives restart, and deletes plant + photo',
    (tester) async {
      final dbFile = File(p.join(tempDir.path, 'journey.sqlite'));
      final clock = FixedClock(DateTime(2026, 6, 10, 9, 0).toUtc());

      final samplePhoto = File(p.join(tempDir.path, 'picked_leaf.png'));
      await tester.runAsync(() => samplePhoto.writeAsBytes(onePixelPng));

      final picker = _FakePhotoPicker(nextPath: samplePhoto.path);
      final scheduler = _FakeReminderScheduler();

      await tester.pumpWidget(
        buildHarness(
          dbFile: dbFile,
          clock: clock,
          photoPicker: picker,
          scheduler: scheduler,
        ),
      );
      await pumpReal(tester);

      // Start Add plant from Today
      await tester.tap(find.text('Add plant'));
      await pumpReal(tester);

      // Capture guidance includes AI scan option and manual fallback
      expect(find.textContaining('Analyze photo with AI'), findsOneWidget);

      // Pick photo from gallery
      await tester.tap(find.text('Gallery'));
      await pumpReal(tester);

      // Open species picker and search via alias
      final formScrollable = find
          .descendant(
            of: find.byType(PlantFormScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final unknownSpeciesTile = find.text("I don't know (Species unknown)");
      await tester.scrollUntilVisible(
        unknownSpeciesTile,
        150,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(unknownSpeciesTile);
      await pumpReal(tester, 1);
      await tester.tap(unknownSpeciesTile);
      await pumpUntilFound(tester, find.byType(SpeciesPickerScreen));
      expect(find.byType(SpeciesPickerScreen), findsOneWidget);
      final speciesSearchField = find.descendant(
        of: find.byType(SpeciesPickerScreen),
        matching: find.byType(TextField),
      );
      await pumpUntilFound(tester, speciesSearchField);
      if (speciesSearchField.evaluate().isEmpty) {
        final texts = find
            .descendant(
              of: find.byType(SpeciesPickerScreen),
              matching: find.byType(Text),
            )
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .toList();
        fail('SpeciesPickerScreen texts: $texts');
      }
      expect(speciesSearchField, findsOneWidget);

      await tester.enterText(speciesSearchField, 'Swiss Cheese');
      await pumpReal(tester, 2);
      expect(find.text('Monstera Deliciosa'), findsOneWidget);

      await tester.tap(find.text('Monstera Deliciosa'));
      await pumpReal(tester);
      await tester.tap(find.text('Select Monstera Deliciosa'));
      await pumpReal(tester);

      // Save plant (scroll down if needed on default viewport)
      final saveButton = find.text('Save plant');
      await tester.scrollUntilVisible(
        saveButton,
        200,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(saveButton);
      await pumpReal(tester, 1);
      await tester.tap(saveButton);
      await pumpUntilFound(tester, find.byType(PlantDetailScreen));
      await pumpReal(tester, 2);

      // Navigated to Plant Detail with generated tasks
      expect(find.text('Monstera Deliciosa'), findsAtLeastNWidgets(1));

      // Clear queued snackbars so they do not cover or delay actions
      ScaffoldMessenger.of(tester.element(find.byType(PlantDetailScreen)))
          .clearSnackBars();
      await pumpReal(tester, 1);

      final detailScrollable = find
          .descendant(
            of: find.byType(PlantDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Check soil and water'),
        200,
        scrollable: detailScrollable,
      );
      expect(find.text('Check soil and water'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Rotate pot for even light'),
        200,
        scrollable: detailScrollable,
      );
      expect(find.text('Rotate pot for even light'), findsOneWidget);

      final doneButton = find.text('Done').first;
      await tester.ensureVisible(doneButton);
      await pumpReal(tester, 1);
      await tester.tap(doneButton);
      await pumpReal(tester, 3);

      // Dismiss the completion confirmation snackbar to verify the queued
      // achievement unlock feedback is shown and dismissible without blocking.
      ScaffoldMessenger.of(tester.element(find.byType(PlantDetailScreen)))
          .hideCurrentSnackBar();
      await pumpUntilFound(
        tester,
        find.textContaining('Achievement unlocked:'),
      );
      await pumpReal(tester, 3);
      expect(find.textContaining('Achievement unlocked:'), findsOneWidget);
      await tester.tap(find.text('Dismiss'));
      await pumpReal(tester, 2);

      final historyTitle = find.text('Completion history');
      await tester.scrollUntilVisible(
        historyTitle,
        200,
        scrollable: detailScrollable,
      );
      expect(historyTitle, findsOneWidget);
      expect(find.text('No completed care recorded yet.'), findsNothing);

      // Simulate app restart by unmounting and remounting with same sqlite file
      await disposeHarness(tester);

      await tester.pumpWidget(
        buildHarness(
          dbFile: dbFile,
          clock: clock,
          photoPicker: picker,
          scheduler: scheduler,
        ),
      );
      await pumpReal(tester);

      // Open Plants tab -> verify plant persisted -> open detail -> verify history
      await tester.tap(find.text('Plants'));
      await pumpReal(tester);
      expect(find.text('Monstera Deliciosa'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Monstera Deliciosa').first);
      await pumpReal(tester);
      final restartedScrollable = find
          .descendant(
            of: find.byType(PlantDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Completion history'),
        200,
        scrollable: restartedScrollable,
      );
      expect(find.text('No completed care recorded yet.'), findsNothing);

      // Confirm owned photo exists before delete
      final photoDir = Directory(p.join(tempDir.path, 'plant_photos'));
      final beforeCount = await tester.runAsync(() => photoDir.list().length);
      expect(beforeCount, 1);

      // Delete plant with confirmation dialog
      await tester.tap(find.byTooltip('Delete plant'));
      await pumpReal(tester, 2);
      expect(find.text('Delete Monstera Deliciosa?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await pumpReal(tester, 4);

      expect(find.text('No plants yet'), findsOneWidget);
      final afterCount = await tester.runAsync(() => photoDir.list().length);
      expect(afterCount, 0);

      await disposeHarness(tester);
    },
  );

  testWidgets(
    'adds unknown-species plant without fabricated tasks and handles denied notifications',
    (tester) async {
      final dbFile = File(p.join(tempDir.path, 'unknown_and_perm.sqlite'));
      final scheduler = _FakeReminderScheduler()
        ..permissionState = NotificationPermissionState.denied;

      await tester.pumpWidget(
        buildHarness(
          dbFile: dbFile,
          clock: FixedClock(DateTime.utc(2026, 6, 10, 9)),
          photoPicker: _FakePhotoPicker(),
          scheduler: scheduler,
        ),
      );
      await pumpReal(tester);

      // Try enabling reminders in Settings with denied permission
      await tester.tap(find.byTooltip('Settings'));
      await pumpReal(tester);
      await tester.tap(find.byType(Switch));
      await pumpReal(tester);
      expect(find.text('Allow local reminders?'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await pumpReal(tester);

      // Still off and explains permission denial without blocking app
      expect(
        find.textContaining('Notification permission is denied'),
        findsOneWidget,
      );
      ScaffoldMessenger.of(tester.element(find.text('Enable care reminders')))
          .clearSnackBars();
      await pumpReal(tester, 1);

      // Navigate back to Today and add an unknown-species plant
      await tester.tap(find.byTooltip('Back'));
      await pumpReal(tester);
      await tester.tap(find.text('Add plant'));
      await pumpReal(tester);

      final formScrollable = find
          .descendant(
            of: find.byType(PlantFormScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'Plant name *'),
        200,
        scrollable: formScrollable,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Plant name *'),
        'Mystery Desk Plant',
      );
      final saveButton = find.text('Save plant');
      await tester.scrollUntilVisible(
        saveButton,
        200,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(saveButton);
      await pumpReal(tester, 1);
      await tester.tap(saveButton);
      await pumpUntilFound(tester, find.byType(PlantDetailScreen));
      await pumpReal(tester, 2);

      // Verify no default schedule is invented and location auto-assigned
      expect(find.text('Mystery Desk Plant'), findsAtLeastNWidgets(1));
      expect(find.text('Species unknown'), findsOneWidget);
      expect(find.text('Location 01'), findsOneWidget);
      expect(find.textContaining('No care tasks yet.'), findsOneWidget);

      await disposeHarness(tester);
    },
  );

  testWidgets(
    'configures custom AI endpoint + key, tests connection, and analyzes plant photo',
    (tester) async {
      final dbFile = File(p.join(tempDir.path, 'ai_journey.sqlite'));
      final samplePhoto = File(p.join(tempDir.path, 'leaf_ai.png'));
      await tester.runAsync(() => samplePhoto.writeAsBytes(onePixelPng));

      final picker = _FakePhotoPicker(nextPath: samplePhoto.path);
      final scheduler = _FakeReminderScheduler();
      final aiConfigRepo = _InMemoryAiConfigRepository();
      final aiAnalyzer = _FakePlantAiAnalyzer();

      final clock = FixedClock(DateTime.utc(2026, 6, 10, 9));

      await tester.pumpWidget(
        buildHarness(
          dbFile: dbFile,
          clock: clock,
          photoPicker: picker,
          scheduler: scheduler,
          aiConfigRepo: aiConfigRepo,
          aiAnalyzer: aiAnalyzer,
        ),
      );
      await pumpReal(tester);

      // Navigate Today -> Settings -> AI provider setup
      await tester.tap(find.byTooltip('Settings'));
      await pumpReal(tester);
      await tester.tap(find.text('AI provider & API key'));
      await pumpUntilFound(tester, find.byType(AiSettingsScreen));
      await pumpReal(tester);

      expect(find.text('How to connect your AI'), findsOneWidget);
      expect(find.text('Provider examples & quick fill'), findsOneWidget);

      final aiScrollable = find
          .descendant(
            of: find.byType(AiSettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'API endpoint URL *'),
        150,
        scrollable: aiScrollable,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'API endpoint URL *'),
        'https://openrouter.ai/api/v1',
      );

      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'Model name *'),
        150,
        scrollable: aiScrollable,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Model name *'),
        'google/gemini-2.5-flash',
      );

      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'API key'),
        150,
        scrollable: aiScrollable,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'API key'),
        'sk-or-secret-9876',
      );
      await tester.scrollUntilVisible(
        find.text('Test connection'),
        200,
        scrollable: aiScrollable,
      );
      await tester.ensureVisible(find.text('Test connection'));
      await tester.tap(find.text('Test connection'));
      await pumpReal(tester, 2);
      expect(
        find.text('Connected to google/gemini-2.5-flash successfully.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Save AI configuration'),
        200,
        scrollable: aiScrollable,
      );
      await tester.ensureVisible(find.text('Save AI configuration'));
      await tester.tap(find.text('Save AI configuration'));
      await pumpReal(tester, 2);
      expect(
        find.text('AI configuration saved securely on this device.'),
        findsOneWidget,
      );

      // Return to Settings and verify key is masked, storage limit is 500 MB,
      // and owner website is DigiKnowHow.
      await tester.tap(find.byTooltip('Back'));
      await pumpReal(tester, 3);
      expect(find.textContaining('sk-o••••9876'), findsAtLeastNWidgets(1));
      expect(find.textContaining('sk-or-secret-9876'), findsNothing);
      final settingsScrollable = find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.textContaining('Published by DigiKnowHow'),
        200,
        scrollable: settingsScrollable,
      );
      expect(find.textContaining('500 MB'), findsAtLeastNWidgets(1));
      expect(
        find.textContaining('https://digiknowhow.com.au/'),
        findsAtLeastNWidgets(1),
      );

      // Return to Today -> Add plant -> pick photo -> Analyze with AI
      await tester.tap(
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byTooltip('Back'),
        ),
      );
      await pumpReal(tester, 3);
      await tester.tap(find.text('Add plant'));
      await pumpReal(tester);

      await tester.tap(find.text('Gallery'));
      await pumpReal(tester);

      await tester.tap(find.text('Analyze photo with AI'));
      await pumpUntilFound(tester, find.text('Apply to plant'));
      expect(find.text('Monstera Deliciosa'), findsOneWidget);
      expect(
        find.text('Healthy foliage with even green color.'),
        findsOneWidget,
      );
      // When user didn't fill name/species/notes first, photo-only scan ran cleanly.
      expect(aiAnalyzer.lastPlantName?.trim() ?? '', isEmpty);
      expect(aiAnalyzer.lastPlantSpecies, isNull);
      expect(aiAnalyzer.lastPlantNotes?.trim() ?? '', isEmpty);

      // Apply AI output to form and save
      final formScrollable = find
          .descendant(
            of: find.byType(PlantFormScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Apply to plant'),
        150,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(find.text('Apply to plant'));
      await pumpReal(tester, 1);
      await tester.tap(find.text('Apply to plant'));
      await pumpReal(tester);
      ScaffoldMessenger.of(tester.element(find.byType(PlantFormScreen)))
          .clearSnackBars();
      await pumpReal(tester, 1);

      // Re-analyzing from the form after details/notes are filled includes them.
      await tester.scrollUntilVisible(
        find.text('Analyze photo with AI'),
        -200,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(find.text('Analyze photo with AI'));
      await pumpReal(tester, 1);
      await tester.tap(find.text('Analyze photo with AI'));
      for (var i = 0; i < 40; i++) {
        if (aiAnalyzer.callCount >= 2 &&
            find.text('Analyze photo with AI').evaluate().isNotEmpty) {
          break;
        }
        await pumpReal(tester, 1);
      }
      expect(aiAnalyzer.callCount, 2);
      expect(aiAnalyzer.lastPlantName, 'Monstera Deliciosa');
      expect(aiAnalyzer.lastPlantSpecies, contains('Monstera deliciosa'));
      expect(
        aiAnalyzer.lastPlantNotes,
        contains('Healthy foliage with even green color.'),
      );

      final saveButton = find.text('Save plant');
      await tester.scrollUntilVisible(
        saveButton,
        200,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(saveButton);
      await pumpReal(tester, 1);
      await tester.tap(saveButton);
      await pumpUntilFound(tester, find.byType(PlantDetailScreen));
      expect(find.byType(PlantDetailScreen), findsOneWidget);
      await pumpReal(tester, 2);

      expect(find.text('Monstera Deliciosa'), findsAtLeastNWidgets(1));
      expect(
        aiAnalyzer.lastConfig?.endpointUrl,
        'https://openrouter.ai/api/v1',
      );

      // Advance 14 days and scan a second photo to record progress
      clock.advance(const Duration(days: 14));
      ScaffoldMessenger.of(tester.element(find.byType(PlantDetailScreen)))
          .clearSnackBars();
      await pumpReal(tester, 1);

      await tester.tap(find.text('Scan & diagnose with AI'));
      await pumpReal(tester, 2);
      await tester.tap(find.text('Gallery').last);
      await pumpUntilFound(tester, find.text('Save photo & progress'));
      expect(
        aiAnalyzer.lastPreviousContext,
        contains('Healthy foliage with even green color.'),
      );
      expect(aiAnalyzer.lastPlantName, 'Monstera Deliciosa');
      expect(aiAnalyzer.lastPlantSpecies, contains('Monstera deliciosa'));
      expect(aiAnalyzer.lastPlantLocation, 'Location 01');
      expect(
        aiAnalyzer.lastPlantNotes,
        contains('Healthy foliage with even green color.'),
      );

      final sheetScrollable = find
          .descendant(
            of: find.byType(AiPlantScanSheet),
            matching: find.byType(Scrollable),
          )
          .first;
      final saveProgressButton = find.text('Save photo & progress');
      await tester.scrollUntilVisible(
        saveProgressButton,
        150,
        scrollable: sheetScrollable,
      );
      await tester.ensureVisible(saveProgressButton);
      await pumpReal(tester, 1);
      await tester.tap(saveProgressButton);
      for (var i = 0; i < 60; i++) {
        if (find.byType(AiPlantScanSheet).evaluate().isEmpty) break;
        await pumpReal(tester, 1);
      }
      if (find.byType(AiPlantScanSheet).evaluate().isNotEmpty) {
        final texts = find
            .descendant(
              of: find.byType(AiPlantScanSheet),
              matching: find.byType(Text),
            )
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .toList();
        fail('AiPlantScanSheet stayed open with texts: $texts');
      }
      expect(find.byType(AiPlantScanSheet), findsNothing);

      final detailScrollable = find
          .descendant(
            of: find.byType(PlantDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.textContaining('Progress (14 days apart'),
        200,
        scrollable: detailScrollable,
      );
      expect(
        find.textContaining('Progress (14 days apart • Location 01)'),
        findsOneWidget,
      );

      await disposeHarness(tester);
    },
  );

  testWidgets(
    'shows storage limit options (increase, archive, clear) when quota is exceeded',
    (tester) async {
      final dbFile = File(p.join(tempDir.path, 'quota.sqlite'));
      final samplePhoto = File(p.join(tempDir.path, 'large_leaf.png'));
      await tester.runAsync(() => samplePhoto.writeAsBytes(onePixelPng));

      final picker = _FakePhotoPicker(nextPath: samplePhoto.path);
      final scheduler = _FakeReminderScheduler();
      final db = AppDatabase.forTesting(NativeDatabase(dbFile));
      final baseStorage = AppPrivatePhotoStorage(
        rootDirectoryProvider: () async => tempDir,
      );

      // Simulate a 600 MB incoming photo against the default 500 MB limit.
      final oversizedStorage = _OversizedMeasurePhotoStorage(
        baseStorage,
        simulatedBytes: 600 * 1024 * 1024,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWith((ref) {
              ref.onDispose(db.close);
              return db;
            }),
            photoStorageProvider.overrideWithValue(oversizedStorage),
            photoPickerProvider.overrideWithValue(picker),
            diagnosisServiceProvider.overrideWithValue(
              BundledSpeciesRepository(
                assetBundle: _LocalSpeciesAssetBundle(realSpeciesJson),
              ),
            ),
            aiConfigRepositoryProvider.overrideWithValue(
              _InMemoryAiConfigRepository(),
            ),
            plantAiAnalyzerProvider.overrideWithValue(_FakePlantAiAnalyzer()),
            reminderSchedulerProvider.overrideWithValue(scheduler),
            clockProvider.overrideWithValue(
              FixedClock(DateTime.utc(2026, 6, 10, 9)),
            ),
          ],
          child: const PlantLoverApp(),
        ),
      );
      await pumpReal(tester);

      await tester.tap(find.text('Add plant'));
      await pumpReal(tester);
      await tester.tap(find.text('Gallery'));
      await pumpReal(tester);

      final formScrollable = find
          .descendant(
            of: find.byType(PlantFormScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'Plant name *'),
        200,
        scrollable: formScrollable,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Plant name *'),
        'Big Palm',
      );
      final saveButton = find.text('Save plant');
      await tester.scrollUntilVisible(
        saveButton,
        200,
        scrollable: formScrollable,
      );
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await pumpUntilFound(tester, find.text('Photo storage limit reached'));

      expect(find.text('Archive older'), findsOneWidget);
      expect(find.text('Clear older'), findsOneWidget);
      expect(find.text('Increase (+500 MB)'), findsOneWidget);

      // Increase limit by 500 MB (now 1000 MB) and allow retry to save cleanly.
      await tester.tap(find.text('Increase (+500 MB)'));
      await pumpUntilFound(tester, find.byType(PlantDetailScreen));
      expect(find.byType(PlantDetailScreen), findsOneWidget);
      expect(find.text('Big Palm'), findsAtLeastNWidgets(1));

      await disposeHarness(tester);
    },
  );
}

class _OversizedMeasurePhotoStorage implements PhotoStorage {
  _OversizedMeasurePhotoStorage(this._delegate, {required this.simulatedBytes});

  final PhotoStorage _delegate;
  final int simulatedBytes;

  @override
  Future<int> measureSourceFileBytes(String sourceFilePath) async =>
      simulatedBytes;

  @override
  Future<String> archivePhoto(String relativePath) =>
      _delegate.archivePhoto(relativePath);

  @override
  Future<void> deletePhoto(String relativePath) =>
      _delegate.deletePhoto(relativePath);

  @override
  Future<int> getPhotoSizeBytes(String relativePath) =>
      _delegate.getPhotoSizeBytes(relativePath);

  @override
  Future<String> importPhoto(String sourceFilePath) =>
      _delegate.importPhoto(sourceFilePath);

  @override
  Future<File?> resolvePhotoFile(String? relativePath) =>
      _delegate.resolvePhotoFile(relativePath);
}
