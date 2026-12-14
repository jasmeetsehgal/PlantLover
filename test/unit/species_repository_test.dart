import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:plant_lover/features/diagnosis/data/bundled_species_repository.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final content = assets[key];
    if (content == null) {
      throw StateError('Asset not found: $key');
    }
    final bytes = Uint8List.fromList(content.codeUnits);
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final content = assets[key];
    if (content == null) {
      throw StateError('Asset not found: $key');
    }
    return content;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BundledSpeciesRepository', () {
    test(
      'loads real bundled species asset with at least 10 indoor species',
      () async {
        final repo = BundledSpeciesRepository(assetBundle: rootBundle);
        final all = await repo.listAllSpecies();
        expect(all.length, greaterThanOrEqualTo(10));
        for (final species in all) {
          expect(species.id, isNotEmpty);
          expect(species.commonName, isNotEmpty);
          expect(species.lightGuidance, isNotEmpty);
          expect(species.wateringGuidance, isNotEmpty);
          expect(species.feedingGuidance, isNotEmpty);
        }
      },
    );

    test('searchSpecies matches common, scientific, and aliases case-insensitively', () async {
      final repo = BundledSpeciesRepository(assetBundle: rootBundle);

      final byCommon = await repo.searchSpecies('monstera');
      expect(byCommon.map((s) => s.id), contains('monstera_deliciosa'));

      final byScientific = await repo.searchSpecies('EPIPREMNUM');
      expect(byScientific.map((s) => s.id), contains('golden_pothos'));

      final byAlias = await repo.searchSpecies("mother-in-law's tongue");
      expect(byAlias.map((s) => s.id), contains('snake_plant'));
    });

    test('throws ContentError when asset is missing', () async {
      final repo = BundledSpeciesRepository(assetBundle: _FakeAssetBundle({}));
      expect(repo.listAllSpecies, throwsA(isA<ContentError>()));
    });

    test('throws ContentError on invalid JSON or schema errors', () {
      expect(
        () => BundledSpeciesRepository.parseSpeciesJson('{bad json'),
        throwsA(isA<ContentError>()),
      );

      expect(
        () => BundledSpeciesRepository.parseSpeciesJson(
          '{"version": 1, "species": []}',
        ),
        throwsA(isA<ContentError>()),
      );

      expect(
        () => BundledSpeciesRepository.parseSpeciesJson('''
          {
            "version": 1,
            "species": [
              {
                "id": "dup",
                "common_name": "Plant A",
                "short_description": "Desc",
                "light_guidance": "Light",
                "watering_guidance": "Water",
                "feeding_guidance": "Feed",
                "default_tasks": []
              },
              {
                "id": "dup",
                "common_name": "Plant B",
                "short_description": "Desc",
                "light_guidance": "Light",
                "watering_guidance": "Water",
                "feeding_guidance": "Feed",
                "default_tasks": []
              }
            ]
          }
        '''),
        throwsA(isA<ContentError>()),
      );

      expect(
        () => BundledSpeciesRepository.parseSpeciesJson('''
          {
            "version": 1,
            "species": [
              {
                "id": "bad_task",
                "common_name": "Plant A",
                "short_description": "Desc",
                "light_guidance": "Light",
                "watering_guidance": "Water",
                "feeding_guidance": "Feed",
                "default_tasks": [
                  {
                    "task_type": "unknown_type",
                    "title": "Do thing",
                    "instructions": "Details",
                    "interval_days": 7
                  }
                ]
              }
            ]
          }
        '''),
        throwsA(isA<ContentError>()),
      );
    });
  });
}
