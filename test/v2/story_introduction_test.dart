import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/domain/story_introduction.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';

void main() {
  test('every active built-in has a public premise and deterministic prologue', () {
    final stories = BuiltInScenarioCatalog.load()
      .where((s) => !BuiltInScenarioCatalog.isRetired(s.id)).toList();
    expect(stories, hasLength(14));
    for (final story in stories) {
      final intro = storyIntroduction(story.id, story.revision);
      expect(intro, isNotNull, reason: story.id);
      expect(intro!.premise.length, greaterThan(200), reason: story.id);
      expect(intro.prologue.length, greaterThan(200), reason: story.id);
      expect(storyIntroduction(story.id, 2), isNull);
    }
  });
}
