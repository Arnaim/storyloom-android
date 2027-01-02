import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/models/relationship.dart';
import 'package:storyloom/models/story.dart';

void main() {
  test('Arcanum existing saves get correct romance eligibility', () {
    final elena = StoryNPC(storyId: 1, name: 'Elena Luminaris');
    final flynn = StoryNPC(storyId: 1, name: 'Flynn Ashwood');
    expect(elena.relationshipProgress(arcanum: true).romanceEligible, true);
    expect(elena.relationshipProgress().romanceEligible, false);
    expect(flynn.relationshipProgress(arcanum: true).romanceEligible, false);
    expect(RelationshipProgress.eligibleFor({'gender': 'female', 'age': 17}), false);
    expect(RelationshipProgress.eligibleFor({'gender': 'female', 'age': 19}), true);
  });

  test('legacy relationship cards are silent without hiding actual dialogue', () {
    expect(StoryMessage(storyId: 1, seq: 2, role: 'system',
      kind: 'relationship', content: "Elena's trust increased.").isRelationshipNotice, true);
    expect(StoryMessage(storyId: 1, seq: 3, role: 'system',
      kind: 'system_event', content: "Elena's trust decreased.").isRelationshipNotice, true);
    expect(StoryMessage(storyId: 1, seq: 4, role: 'assistant',
      content: 'My trust increased.').isRelationshipNotice, false);
  });

  test('legacy trust maps to five levels without implying romance', () {
    for (final entry in <double, int>{
      -100: 1, -25: 2, 0: 2, 10: 3, 40: 4, 75: 5, 100: 5,
    }.entries) {
      final p = RelationshipProgress(trust: entry.key, romanceEligible: true);
      expect(p.trustLevel, entry.value);
      expect(p.romanceLevel, 0);
    }
  });

  test('romance stages are distinct from trust', () {
    for (final entry in <double, int>{
      0: 0, 15: 1, 35: 2, 55: 3, 75: 4, 90: 5,
    }.entries) {
      final p = RelationshipProgress(
        trust: 100, romanceEligible: true, romance: entry.key,
      );
      expect(p.trustLevel, 5);
      expect(p.romanceLevel, entry.value);
    }
  });

  test('per-turn limits prevent instant romance and allow regression', () {
    final start = RelationshipProgress(trust: 40, romanceEligible: true);
    final one = start.apply(trustDelta: 1000, romanceDelta: 1000);
    expect(one.trust, 80);
    expect(one.romance, 10);
    expect(one.romanceLevel, 0);
    final two = one.apply(romanceDelta: 10);
    expect(two.romanceLevel, 1);
    final three = two.apply(romanceDelta: -1000);
    expect(three.romanceLevel, 0);
  });

  test('low trust and ineligible characters cannot gain romance', () {
    final stranger = RelationshipProgress(trust: 0, romanceEligible: true);
    expect(stranger.apply(trustDelta: 40, romanceDelta: 10).romance, 0);
    final other = RelationshipProgress(
      trust: 100, romanceEligible: false, romance: 100,
    );
    expect(other.apply(romanceDelta: 10).romance, 0);
  });

  test('existing saves, serialization and malformed scores', () {
    final old = RelationshipProgress.fromDetails(
      trust: 60, romanceEligible: true, details: {'description': 'Character'},
    );
    expect(old.romance, 0);
    final updated = old.apply(romanceDelta: 5);
    final data = updated.saveDetails({'description': 'Character'});
    expect(data['description'], 'Character');
    expect(RelationshipProgress.fromDetails(
      trust: 60, romanceEligible: true, details: data,
    ).romance, 5);
    expect(RelationshipProgress.fromDetails(
      trust: double.nan, romanceEligible: true,
      details: {'_romance_score': 'invalid'},
    ).romance, 0);
    expect(RelationshipProgress(trust: 1, romanceEligible: true,
      romance: double.infinity).romance, 0);
  });
}
