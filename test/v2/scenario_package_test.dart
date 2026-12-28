import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/data/seed_scenarios.dart';
import 'package:storyloom/v2/domain/character_profile.dart';
import 'package:storyloom/v2/domain/json_value.dart';
import 'package:storyloom/v2/domain/scenario_assets.dart';
import 'package:storyloom/v2/domain/scenario_definition.dart';
import 'package:storyloom/v2/domain/scenario_package.dart';
import 'package:storyloom/v2/domain/scenario_validation.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_catalog.dart';
import 'package:storyloom/v2/infrastructure/legacy_scenario_importer.dart';

const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGOQ908E'
    'AAFgANDhdqufAAAAAElFTkSuQmCC';
const _jpeg =
    '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8U'
    'HRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgN'
    'DRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy'
    'MjL/wAARCAABAAEDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAE'
    'CAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKB'
    'kaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZ'
    'WmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5'
    'usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQE'
    'BAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBh'
    'JBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZH'
    'SElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanq'
    'KmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oA'
    'DAMBAAIRAxEAPwDgqKKK7zyT/9k=';
const _webp =
    'UklGRjQAAABXRUJQVlA4ICgAAACwAQCdASoBAAEAAUAmJZACdLoABGaAAP72E1+L'
    'YpDcz/sWctgWIAAA';

ScenarioAsset _asset(String id) =>
    ScenarioAsset(id: id, mimeType: 'image/png', bytes: base64Decode(_png));

ScenarioDefinition _scenario({
  Map<String, Object?> source = const {},
  Map<String, Object?> actorSource = const {},
  Map<String, Object?> locationSource = const {},
}) => ScenarioDefinition(
  id: 'custom:lantern',
  revision: 1,
  title: 'The Lantern Room',
  rating: AudienceRating.general,
  rpgEnabled: false,
  actors: [ScenarioEntity(id: 'npc:mira', name: 'Mira', source: actorSource)],
  locations: [
    ScenarioEntity(id: 'location:hall', name: 'Hall', source: locationSource),
  ],
  source: source,
);

Map<String, Object?> _legacy() => {
  'id': 47,
  'title': 'Arcanum Academy',
  'description': 'A custom story with a familiar title.\nPreserve this line.',
  'genre': 'Mystery',
  'tags': ['lanterns'],
  'premise': 'Read the missing page.',
  'opening_scene': 'The lantern glows at dusk.',
  'world_description': 'A quiet hall.',
  'rules': 'A prose URL stays text: https://example.test/story.',
  'tone': 'Thoughtful',
  'narrator_style': 'Close third person',
  'content_rating': 'mature',
  'rpg_enabled': 0,
  'player_role': 'Visitor',
  'npcs': [
    {
      'name': '  Mira   Vale  ',
      'ageYears': 13,
      'description': 'A young apprentice, age 13.',
      'goals': ['Find the missing page.'],
      'secrets': ['The missing page is beneath the lantern.'],
    },
  ],
  'locations': [
    {'name': 'North  Hall', 'description': 'The door is unlocked.'},
  ],
  'lore': [
    {
      'name': 'Lantern',
      'type': 'object',
      'description': 'Private author lore.',
    },
  ],
  'opening_suggestions': ['Examine the lantern.'],
  'is_sample': 1,
  'play_count': 22,
  'seed_version': 9,
  'author': 'A custom author',
  'cover_art': 'assets/covers/scenario1.jpg',
  'background_art': null,
  'forks': [
    {
      'id': 'page-found',
      'label': 'Read the page',
      'triggers': [
        {'type': 'fact', 'key': 'page', 'op': 'eq', 'value': true},
      ],
      'leadsTo': 'A private future ending.',
      'openingScene': 'The future lantern is dark.',
    },
    {
      'id': 'wait',
      'label': 'Wait here',
      'triggers': [],
      'leads_to': 'Another raw legacy branch.',
      'opening_scene': null,
    },
  ],
};

/// Valid JPEG APP15 segments provide padding without changing the raster or
/// relying on a large decoder fixture. Each segment's size fits its 16-bit field.
Uint8List _jpegAtSize(int length) {
  final original = base64Decode(_jpeg);
  final result = Uint8List(length);
  result.setRange(0, 2, original);
  var offset = 2;
  var remaining = length - original.length;
  while (remaining > 0) {
    var size = math.min(remaining, 65537);
    if (remaining > size && remaining - size < 4) {
      size -= 4;
    }
    result[offset] = 0xff;
    result[offset + 1] = 0xef;
    result[offset + 2] = (size - 2) >> 8;
    result[offset + 3] = (size - 2) & 0xff;
    offset += size;
    remaining -= size;
  }
  result.setRange(offset, length, original, 2);
  return result;
}

int _jsonNodes(Object? value) {
  if (value is Map) {
    return 1 +
        value.length +
        value.values.fold(0, (sum, item) => sum + _jsonNodes(item));
  }
  if (value is List) {
    return 1 + value.fold(0, (sum, item) => sum + _jsonNodes(item));
  }
  return 1;
}

void main() {
  const codec = ScenarioPackageCodec();
  const importer = LegacyScenarioImporter();

  group('Portable scenario packages', () {
    test(
      'all 16 built-ins round trip every authored value and legacy alias',
      () {
        final definitions = LegacyScenarioCatalog().load();
        expect(definitions, hasLength(16));
        for (final scenario in definitions) {
          final package = ScenarioPackage(scenario: scenario);
          final encoded = codec.encode(package);
          final restored = codec.decodeBytes(utf8.encode(encoded));
          expect(
            restored.scenario.toJson(),
            scenario.toJson(),
            reason: scenario.id,
          );
          expect(restored.assets, isEmpty);
          expect(codec.encode(restored), encoded);
          expect(
            restored.scenario.source['cover_art'],
            scenario.source['cover_art'],
          );
          expect(
            restored.scenario.source['forks'],
            scenario.source['forks'],
            reason: 'Raw future branches remain author data.',
          );
        }
      },
    );

    test('references resolve exact attachments and encoding is canonical', () {
      final scenario = _scenario(
        source: {
          'cover_art': 'scenario-asset:cover',
          'background_art': 'scenario-asset:hall',
          'npcs': [
            {'name': 'Original name', 'image': 'scenario-asset:portrait'},
          ],
          'locations': [
            {'name': 'Original location', 'image': 'scenario-asset:hall'},
          ],
        },
        actorSource: {'image': 'scenario-asset:portrait'},
        locationSource: {'image': 'scenario-asset:hall'},
      );
      final assets = [_asset('portrait'), _asset('hall'), _asset('cover')];
      final package = ScenarioPackage(scenario: scenario, assets: assets);
      assets.clear();
      expect(package.assets.map((asset) => asset.id), [
        'cover',
        'hall',
        'portrait',
      ]);
      expect(() => package.assets.clear(), throwsUnsupportedError);
      final restored = codec.decode(codec.encode(package));
      expect(restored.scenario.toJson(), scenario.toJson());
      expect(
        restored.assets.map((asset) => asset.toJson()),
        package.assets.map((asset) => asset.toJson()),
      );
      expect(
        codec.encode(
          ScenarioPackage(scenario: scenario, assets: package.assets.reversed),
        ),
        codec.encode(package),
      );
      expect(package.toJson().keys.toSet(), {
        'format',
        'version',
        'scenario',
        'assets',
      });
      expect(package.toJson()['format'], 'storyloom.scenario');
      expect(package.toJson()['version'], 1);
      final refs = ScenarioArtwork.referencedAssetIds(scenario);
      expect(refs, {'cover', 'hall', 'portrait'});
      expect(() => refs.add('extra'), throwsUnsupportedError);
    });

    test('a scenario at its node limit can export with all 64 attachments', () {
      const profileLists = ['values', 'fears', 'knowledge', 'secrets'];
      final actors = List.generate(
        190,
        (index) => <String, Object?>{
          'id': 'npc:$index',
          'name': 'Actor $index',
          'source': <String, Object?>{
            for (final field in profileLists)
              field: List.filled(128, 'Authored detail.'),
            if (index < 64) 'image': 'scenario-asset:image-$index',
          },
        },
      );
      final document = {
        ..._scenario().toJson(),
        'actors': actors,
        'locations': <Object?>[],
      };
      var excess = _jsonNodes(document) - ScenarioValidator.maxJsonNodes;
      expect(excess, greaterThan(0));
      final lastProfile = actors.last['source'] as Map<String, Object?>;
      for (final field in profileLists) {
        final values = lastProfile[field] as List<String>;
        final remove = math.min(excess, values.length);
        lastProfile[field] = values.sublist(remove);
        excess -= remove;
      }
      expect(excess, 0);
      final scenario = ScenarioDefinition.fromJson(document);
      expect(_jsonNodes(scenario.toJson()), ScenarioValidator.maxJsonNodes);
      final package = ScenarioPackage(
        scenario: scenario,
        assets: List.generate(64, (index) => _asset('image-$index')),
      );
      expect(
        _jsonNodes(package.toJson()),
        greaterThan(ScenarioValidator.maxJsonNodes),
      );
      final encoded = codec.encode(package);
      expect(codec.encode(codec.decode(encoded)), encoded);
    });

    test('missing, unused and duplicate attachments cannot form a package', () {
      final scenario = _scenario(source: {'cover_art': 'scenario-asset:cover'});
      final cover = _asset('cover');
      for (final attachments in <List<ScenarioAsset>>[
        [],
        [_asset('another')],
        [cover, _asset('unused')],
        [cover, cover],
      ]) {
        expect(
          () => ScenarioPackage(scenario: scenario, assets: attachments),
          throwsFormatException,
        );
      }
      expect(
        () => ScenarioPackage(
          scenario: _scenario(),
          assets: List.generate(65, (index) => _asset('asset-$index')),
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('64'),
          ),
        ),
      );
    });

    test('aggregate artwork size is bounded before publication', () {
      final bytes = _jpegAtSize(ScenarioAsset.maxBytes);
      final assets = List.generate(
        5,
        (index) => ScenarioAsset(
          id: 'large-$index',
          mimeType: 'image/jpeg',
          bytes: bytes,
        ),
      );
      expect(assets.first.bytes.length, ScenarioAsset.maxBytes);
      expect(
        () => ScenarioPackage(scenario: _scenario(), assets: assets),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('eight MiB'),
          ),
        ),
      );
      expect(
        () => ScenarioAsset(
          id: 'too-large',
          mimeType: 'image/jpeg',
          bytes: bytes.followedBy([0]),
        ),
        throwsFormatException,
      );
    });

    test('only the exact scenario envelope is accepted', () {
      final valid = ScenarioPackage(scenario: _scenario()).toJson();
      for (final document in [
        {...valid, 'version': 2},
        {...valid, 'version': 1.0},
        {...valid, 'format': 'storyloom.adventure'},
        {...valid, 'assets': null},
        {...valid, 'apiKey': 'not part of authoring'},
        {...valid, 'worldState': {}},
        {'format_version': 2, 'type': 'single_story', 'scenario': _legacy()},
        {'format_version': 2, 'type': 'all_stories', 'stories': []},
        _legacy(),
      ]) {
        expect(() => codec.decode(jsonEncode(document)), throwsFormatException);
      }
      final scenario = _scenario().toJson();
      scenario['source'] = {
        'provider': {'apiKey': 'not scenario data'},
      };
      expect(
        () => ScenarioPackage.fromJson({...valid, 'scenario': scenario}),
        throwsFormatException,
      );
    });
  });

  group('Portable raster artwork', () {
    test('PNG, JPEG and WebP retain exact immutable bytes and MIME type', () {
      for (final (mimeType, encoded) in [
        ('image/png', _png),
        ('image/jpeg', _jpeg),
        ('image/webp', _webp),
      ]) {
        final original = base64Decode(encoded);
        final asset = ScenarioAsset(
          id: 'cover',
          mimeType: mimeType,
          bytes: original,
        );
        original[0] = 0;
        expect(base64Encode(asset.bytes), encoded);
        expect((asset.width, asset.height), (1, 1));
        expect(() => asset.bytes[0] = 0, throwsUnsupportedError);
        expect(
          () => asset.bytes.buffer.asUint8List()[0] = 0,
          throwsUnsupportedError,
        );
        expect(asset.toJson(), {
          'id': 'cover',
          'mimeType': mimeType,
          'data': encoded,
        });
        expect(ScenarioAsset.fromJson(asset.toJson()).bytes, asset.bytes);
      }
    });

    test(
      'format, signature, byte values and bounded dimensions are checked',
      () {
        final oversizedCanvas = base64Decode(_png);
        ByteData.sublistView(oversizedCanvas).setUint32(16, 4097);
        final animated = base64Decode(_png);
        animated.setRange(37, 41, ascii.encode('acTL'));
        for (final (mimeType, bytes) in <(String, List<int>)>[
          ('image/png', []),
          ('image/png', base64Decode(_jpeg)),
          ('image/jpeg', base64Decode(_png)),
          ('image/webp', base64Decode(_webp).sublist(0, 30)),
          ('image/gif', [71, 73, 70]),
          ('image/svg+xml', utf8.encode('<svg/>')),
          ('image/png', oversizedCanvas),
          ('image/png', animated),
          ('image/png', [-1]),
          ('image/png', [256]),
        ]) {
          expect(
            () => ScenarioAsset(id: 'cover', mimeType: mimeType, bytes: bytes),
            throwsFormatException,
          );
        }
        for (final id in [
          '',
          '.cover',
          '../cover',
          'x..y',
          'a/b',
          'a:b',
          'x\n',
          'x' * 129,
        ]) {
          expect(() => _asset(id), throwsFormatException, reason: id);
        }
      },
    );

    test('attachment JSON is exact and malformed data is never echoed', () {
      final valid = _asset('cover').toJson();
      for (final raw in [
        {...valid, 'path': '/private/image.png'},
        {...valid}..remove('id'),
        {...valid, 'data': 123},
        {...valid, 'data': '${_png.substring(0, 3)}%4F${_png.substring(4)}'},
        {...valid, 'data': 'not-base64: private supplied text'},
      ]) {
        expect(() => ScenarioAsset.fromJson(raw), throwsFormatException);
      }
      try {
        ScenarioAsset.fromJson({...valid, 'data': 'private supplied text!'});
        fail('Invalid attachment should fail.');
      } on FormatException catch (error) {
        expect(error.toString(), isNot(contains('private supplied text')));
        expect(error.source, isNull);
      }
    });

    test('bundled aliases resolve for display without changing source', () {
      for (var index = 1; index <= 16; index++) {
        final canonical =
            'assets/covers/scenario${index.toString().padLeft(2, '0')}.jpg';
        final authored = 'assets/covers/scenario$index.jpg';
        expect(ScenarioArtwork.resolveBundled(canonical), canonical);
        expect(ScenarioArtwork.resolveBundled(authored), canonical);
        expect(
          () => ScenarioArtwork.validateReference(authored),
          returnsNormally,
        );
        final package = ScenarioPackage(
          scenario: _scenario(source: {'cover_art': authored}),
        );
        expect(
          codec.decode(codec.encode(package)).scenario.source['cover_art'],
          authored,
        );
      }
      expect(
        ScenarioArtwork.resolveBundled('assets/branding/logo.png'),
        'assets/branding/logo.png',
      );
      expect(ScenarioArtwork.resolveBundled('scenario-asset:cover'), isNull);
      for (final reference in [
        null,
        '',
        'scenario-asset:cover.v1-2',
        'assets/branding/logo.png',
      ]) {
        expect(
          () => ScenarioArtwork.validateReference(reference),
          returnsNormally,
        );
      }
    });

    test('local, network, traversal and unknown art fail in every explicit position', () {
      for (final reference in [
        '/tmp/cover.png',
        r'C:\private\cover.jpg',
        'file:///private/cover.png',
        'content://images/1',
        'https://example.test/cover.png',
        'http://example.test/cover.jpg',
        'data:image/png;base64,$_png',
        '../cover.png',
        'assets/covers/../branding/logo.png',
        'assets/covers/scenario00.jpg',
        'assets/covers/scenario17.jpg',
        'assets/covers/scenario01.jpg\n',
        'assets/covers/scenario1.jpg\n',
        'assets/other.png',
        'scenario-asset:../cover',
        'scenario-asset:',
        ' scenario-asset:cover',
        ' ',
        1,
      ]) {
        expect(
          () => ScenarioArtwork.validateReference(reference),
          throwsFormatException,
        );
      }
      const invalid = 'file:///private/image.png';
      for (final scenario in [
        _scenario(source: {'cover_art': invalid}),
        _scenario(source: {'background_art': invalid}),
        _scenario(actorSource: {'image': invalid}),
        _scenario(locationSource: {'image': invalid}),
        _scenario(
          source: {
            'npcs': [
              {'name': 'Old actor', 'image': invalid},
            ],
          },
        ),
        _scenario(
          source: {
            'locations': [
              {'name': 'Old location', 'image': invalid},
            ],
          },
        ),
      ]) {
        expect(
          () => ScenarioArtwork.referencedAssetIds(scenario),
          throwsFormatException,
        );
        expect(
          () => ScenarioPackage(scenario: scenario),
          throwsFormatException,
        );
      }
      expect(
        () => ScenarioPackage(
          scenario: _scenario(source: {'description': invalid}),
        ),
        returnsNormally,
        reason: 'Prose is not an artwork reference.',
      );
    });
  });

  group('Bounded scenario JSON decoding', () {
    test('decoded duplicate keys and malformed grammar are rejected', () {
      for (final text in [
        '{"a":1,"a":2}',
        r'{"id":1,"\u0069d":2}',
        '{"nested":[{"name":"one","name":"two"}]}',
        '{"a":1,}',
        '[1,]',
        '{"a" 1}',
        '[01]',
        '[+1]',
        '[1.]',
        '[1e]',
        '[NaN]',
        '[1e9999]',
        '[9223372036854775808]',
        '{"a":"unterminated}',
        r'{"a":"\q"}',
        '{} {}',
        '',
      ]) {
        expect(
          () => parseScenarioJson(text),
          throwsFormatException,
          reason: text,
        );
      }
      expect(
        parseScenarioJson(' {"a":[-2,1.25,1e2,true,false,null,"\\u263a"]} '),
        {
          'a': [-2, 1.25, 100.0, true, false, null, '☺'],
        },
      );
      final package = codec.encode(ScenarioPackage(scenario: _scenario()));
      expect(
        () => codec.decode(
          package.replaceFirst('"version":1', '"version":1,"version":1'),
        ),
        throwsFormatException,
      );
    });

    test(
      'byte, depth and node limits apply before recursive model conversion',
      () {
        expect(
          () => parseScenarioJson('${'[' * 32}0${']' * 32}'),
          returnsNormally,
        );
        expect(
          () => parseScenarioJson('${'[' * 33}0${']' * 33}'),
          throwsFormatException,
        );
        expect(
          () => parseScenarioJson('[${List.filled(100000, '0').join(',')}]'),
          throwsFormatException,
        );
        expect(
          () => parseScenarioJson('"éé"', maxBytes: 5),
          throwsFormatException,
        );
        expect(parseScenarioJson('"éé"', maxBytes: 6), 'éé');
        expect(
          () => codec.decode('${' ' * ScenarioPackageCodec.maxBytes}{}'),
          throwsFormatException,
        );
        expect(
          () => codec.decodeBytes(Uint8List(ScenarioPackageCodec.maxBytes + 1)),
          throwsFormatException,
        );
        final cycle = <String, Object?>{};
        cycle['self'] = cycle;
        expect(() => ScenarioPackage.fromJson(cycle), throwsFormatException);
        expect(
          () => ScenarioPackage.fromJson({1: 'non-string key'}),
          throwsFormatException,
        );
      },
    );

    test(
      'invalid UTF-8 and unpaired Unicode cannot enter an authoring document',
      () {
        for (final bytes in [
          [0x7b, 0xff, 0x7d],
          [0xed, 0xa0, 0x80],
          [0xc0, 0x80],
          [256],
          [-1],
        ]) {
          expect(() => codec.decodeBytes(bytes), throwsFormatException);
        }
        expect(() => parseScenarioJson(r'"\ud800"'), throwsFormatException);
        expect(() => parseScenarioJson(r'"\udc00"'), throwsFormatException);
        expect(
          () => parseScenarioJson('"${String.fromCharCode(0xd800)}"'),
          throwsFormatException,
        );
        expect(parseScenarioJson(r'"\ud83c\udf1f"'), '🌟');
        expect(
          () => parseScenarioJson(
            '{}',
            maxBytes: ScenarioPackageCodec.maxBytes + 1,
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('Explicit legacy authoring import', () {
    test(
      'custom identity never follows a built-in title or a legacy database ID',
      () {
        final raw = _legacy();
        final scenario = importer.adapt(raw, scenarioId: 'custom:my-academy');
        expect(scenario.id, 'custom:my-academy');
        expect(scenario.id, isNot('legacy:arcanum-academy'));
        expect(scenario.revision, 1);
        expect(scenario.title, raw['title']);
        expect(scenario.rating, AudienceRating.mature);
        expect(scenario.rpgEnabled, isFalse);
        expect(scenario.actors.single.id, 'npc:mira%20vale');
        expect(scenario.actors.single.name, '  Mira   Vale  ');
        expect(scenario.locations.single.id, 'location:north%20hall');
        expect(scenarioCharacters(scenario).single.ageYears, 13);
        final retained = {...raw}
          ..removeWhere(
            (key, _) =>
                {'id', 'is_sample', 'play_count', 'seed_version'}.contains(key),
          );
        expect(scenario.source, retained);
        expect(scenario.source['forks'], raw['forks']);
        expect(scenario.actors.single.source['secrets'], [
          'The missing page is beneath the lantern.',
        ]);
        expect(
          importer
              .decode(jsonEncode(raw), scenarioId: 'custom:my-academy')
              .toJson(),
          scenario.toJson(),
        );
        final exported = codec.decode(
          codec.encode(ScenarioPackage(scenario: scenario)),
        );
        expect(exported.scenario.toJson(), scenario.toJson());
        for (final id in [
          'legacy:arcanum-academy',
          'legacy:anything',
          'LEGACY:anything',
        ]) {
          expect(
            () => importer.adapt(raw, scenarioId: id),
            throwsFormatException,
          );
        }
      },
    );

    test('all 16 frozen seed sources can become separate custom revisions', () {
      for (var index = 0; index < SeedScenarios.all.length; index++) {
        final raw = SeedScenarios.all[index];
        final scenario = importer.adapt(
          raw,
          scenarioId: 'custom:copied-$index',
        );
        expect(scenario.id, 'custom:copied-$index');
        expect(scenario.source, raw);
        expect(scenario.rating.name, raw['content_rating']);
        expect(
          codec
              .decode(codec.encode(ScenarioPackage(scenario: scenario)))
              .scenario
              .toJson(),
          scenario.toJson(),
        );
      }
    });

    test(
      'name collisions, missing rating and invalid flags cannot be guessed',
      () {
        final raw = _legacy();
        for (final field in ['npcs', 'locations']) {
          final original = (raw[field] as List).single as Map;
          final name = original['name'] as String;
          final colliding = {
            ...original,
            'name': name.trim().replaceAll(RegExp(r'\s+'), ' ').toUpperCase(),
          };
          expect(
            () => importer.adapt({
              ...raw,
              field: [original, colliding],
            }, scenarioId: 'custom:collision'),
            throwsFormatException,
          );
        }
        for (final changes in [
          {'content_rating': null},
          {'content_rating': 'adult'},
          {'rpg_enabled': 1.0},
          {'rpg_enabled': 'true'},
          {'is_sample': 1.0},
          {'id': -1},
          {'seed_version': 'latest'},
        ]) {
          expect(
            () => importer.adapt({
              ...raw,
              ...changes,
            }, scenarioId: 'custom:invalid'),
            throwsFormatException,
          );
        }
        final general = importer.adapt({
          ...raw,
          'content_rating': 'general',
        }, scenarioId: 'custom:general');
        expect(general.rating, AudienceRating.general);
        expect(scenarioCharacters(general).single.ageYears, 13);
      },
    );

    test('backup wrappers, credentials and nonportable images require an authoring copy', () {
      final raw = _legacy();
      for (final document in [
        {'scenario': raw},
        {
          'format_version': 2,
          'type': 'single_story',
          'scenario': raw,
          'messages': [],
        },
        {
          ...raw,
          'settings': {'apiKey': 'private'},
        },
        {...raw, 'provider': 'remote'},
        {...raw, 'cover_art': '/private/old-cover.png'},
        {...raw, 'background_art': 'https://example.test/cover.png'},
        {
          ...raw,
          'npcs': [
            {'name': 'Mira', 'image': 'content://old-image/1'},
          ],
        },
      ]) {
        expect(
          () => importer.decode(
            jsonEncode(document),
            scenarioId: 'custom:import',
          ),
          throwsFormatException,
        );
      }
      expect(raw['cover_art'], 'assets/covers/scenario1.jpg');
      expect(raw['id'], 47);
    });

    test(
      'standalone legacy decode uses the same duplicate and size guards',
      () {
        final text = jsonEncode(_legacy());
        final duplicate = text.replaceFirst('"id":47', '"id":47,"id":48');
        expect(
          () => importer.decode(duplicate, scenarioId: 'custom:copy'),
          throwsFormatException,
        );
        expect(
          () => importer.decode(
            '${' ' * LegacyScenarioImporter.maxBytes}$text',
            scenarioId: 'custom:copy',
          ),
          throwsFormatException,
        );
        expect(
          () => importer.decode(
            '${'[' * 33}0${']' * 33}',
            scenarioId: 'custom:copy',
          ),
          throwsFormatException,
        );
        expect(
          () => importer.decode('[]', scenarioId: 'custom:copy'),
          throwsFormatException,
        );
        final raw = _legacy();
        final before = canonicalJson(raw);
        final imported = importer.adapt(raw, scenarioId: 'custom:copy');
        expect(canonicalJson(raw), before);
        (raw['npcs'] as List).clear();
        expect(imported.actors.single.name, '  Mira   Vale  ');
        expect(imported.source['npcs'], hasLength(1));
      },
    );
  });
}
