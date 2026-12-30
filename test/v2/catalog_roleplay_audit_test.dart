import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';

void main() {
  final all = BuiltInScenarioCatalog.allRevisions();
  final latest = BuiltInScenarioCatalog.load()
      .where((scenario) => !BuiltInScenarioCatalog.isRetired(scenario.id)).toList();

  test('all fourteen roleplay editions preserve revision two outside narration guides', () {
    expect(latest, hasLength(14));
    for (final story in latest) {
      expect(story.revision, 3);
      final previous = all.singleWhere((s) => s.id == story.id && s.revision == 2);
      expect(BuiltInScenarioCatalog.matches(previous), isTrue);
      expect(BuiltInScenarioCatalog.matches(story), isTrue);
      final actualSource = Map<String, Object?>.of(story.source)
        ..remove('opening_scene')..remove('narrator_style');
      final previousSource = Map<String, Object?>.of(previous.source)
        ..remove('opening_scene')..remove('narrator_style');
      expect(canonicalJson({...story.toJson(), 'revision': 2, 'source': actualSource}),
        canonicalJson({...previous.toJson(), 'source': previousSource}), reason: story.id);
      final opening = story.source['opening_scene']! as String;
      final style = story.source['narrator_style']! as String;
      expect(opening.split(RegExp(r'\s+')).length, lessThanOrEqualTo(125), reason: story.id);
      expect(opening, isNot(previous.source['opening_scene']));
      expect(style, isNot(previous.source['narrator_style']));
      final lines = opening.split('\n').where((line) => line.contains(': "')).toList();
      expect(lines, isNotEmpty, reason: story.id);
      final names = story.actors.map((actor) => actor.name).toSet();
      for (final line in lines) {
        expect(names, contains(line.split(': "').first), reason: story.id);
      }
    }
  });
}
