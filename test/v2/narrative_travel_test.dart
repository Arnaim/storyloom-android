import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/domain/narrative_travel.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/simulation_models.dart';
import 'package:storyyou/v2/domain/world_state.dart';

void main() {
  final scenario = ScenarioDefinition(
    id: 'travel-test', revision: 1, title: 'Travel test',
    rating: AudienceRating.general, rpgEnabled: false,
    actors: [],
    locations: [ScenarioEntity(id: 'garden', name: 'Garden', source: {})],
    source: {},
  );
  final state = WorldState.initial(scenario, mode: ExperienceMode.story,
    playerName: 'Player', randomSeed: 7);
  NarrativeTravel? candidate(String text) => NarrativeTravel.candidate(
    scenario, state, PlayerAction.roleplay(text), narrativeSimulationRulesVersion);

  test('only clear affirmative actions authorize a known destination', () {
    expect(candidate('*I walk to the Garden.*')?.destination.id, 'garden');
    expect(candidate('*I enter Garden.*')?.destination.id, 'garden');
    for (final text in [
      'I walk to the Garden.',
      '*I do not walk to the Garden.*',
      '*I wonder if I should walk to the Garden.*',
      '*I walk to the Moon.*',
      '*I walk to Garden.* Hello.',
      '*I walk to Garden.* *I change my mind.*',
    ]) {
      expect(candidate(text), isNull, reason: text);
    }
  });

  test('outcome metadata is exact and never part of the accepted prose', () {
    final outcome = NarrativeTravel.decode('You arrive.\n[[SCENE_MOVE:ARRIVED]]');
    expect(outcome.narration, 'You arrive.');
    expect(outcome.arrived, isTrue);
    expect(NarrativeTravel.decode('A door blocks the way.\n[[SCENE_MOVE:STAY]]').arrived, isFalse);
    for (final text in [
      'No marker.',
      '[[SCENE_MOVE:ARRIVED]]',
      'Text\n[[SCENE_MOVE:UNKNOWN]]',
      'Text\n[[SCENE_MOVE:ARRIVED]]\n[[SCENE_MOVE:STAY]]',
    ]) {
      expect(() => NarrativeTravel.decode(text), throwsFormatException);
    }
  });
}
