import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/local_turn_planner.dart';
import 'package:storyyou/v2/application/turn_context.dart';
import 'package:storyyou/v2/application/turn_journal.dart';
import 'package:storyyou/v2/domain/experience_policy.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/domain/world_state.dart';
import 'package:storyyou/v2/infrastructure/built_in_scenario_catalog.dart';

void main() {
  final scenarios = BuiltInScenarioCatalog.load()
      .where((scenario) => !BuiltInScenarioCatalog.isRetired(scenario.id))
      .toList();
  final profile = AiProfile(
    id: 'catalog-audit',
    provider: AiProvider.openRouter,
    model: 'openrouter/free',
    freeOnly: true,
  );
  test('the launch catalog has fourteen distinct immutable stories', () {
    expect(scenarios, hasLength(14));
    expect(scenarios.map((scenario) => scenario.id).toSet(), hasLength(14));
    expect(scenarios.every(BuiltInScenarioCatalog.matches), isTrue);
  });

  test('response style is durable and preserved when decoding a retry', () {
    for (final style in ResponseStyle.values) {
      final intent = TurnIntent(
        requestId: 'style-test', sourceId: 'audit', expectedHead: 0,
        action: PlayerAction.opening(), profile: profile, responseStyle: style,
      );
      final restored = TurnIntent.fromJson(intent.toJson());
      expect(restored.responseStyle, style);
      expect(restored.maxOutputTokens, intent.maxOutputTokens);
      if (style == ResponseStyle.balanced) {
        expect(intent.toJson().containsKey('responseStyle'), isFalse);
      }
    }
  });

  for (final scenario in scenarios) {
    final policy = ExperiencePolicy.fromScenario(scenario);
    for (final mode in policy.allowedModes) {
      test('${scenario.id}: ${mode.name} opening fits the default context', () {
        final initial = WorldState.initial(
          scenario, mode: mode, playerName: 'Audit player', randomSeed: 13,
          adultOptIn: scenario.rating == AudienceRating.mature,
        );
        final snapshot = canonicalJson(initial.toJson());
        final definition = canonicalJson(scenario.toJson());
        final action = PlayerAction.opening();
        final intent = TurnIntent(
          requestId: 'catalog-opening', sourceId: 'audit', expectedHead: 0,
          action: action, profile: profile, inputTokenBudget: 8000,
        );
        final plan = const LocalTurnPlanner().plan(
          scenario: scenario, before: initial, action: action,
          revision: 1, requestId: intent.requestId,
        );
        AiRequest build() => const TurnContextBuilder().narration(
          intent: intent, scenario: scenario, before: initial,
          planned: plan.state, history: const [],
        );
        final request = build();
        final data = decodeObject(request.messages.last.text);
        expect(request.estimatedInputTokens, lessThanOrEqualTo(8000));
        final system = request.messages.first.text;
        expect(system, contains('dialogue-first roleplay'));
        expect(system, contains(ResponseStyle.balanced.guidance));
        expect(system, contains('say is spoken dialogue; act is not speech'));
        expect(system, contains('secret actions they did not witness'));
        expect(data['mode'], mode.name);
        expect(data['action'], action.toJson());
        expect(data['playerLocationAfter'], plan.state.actorLocations['player']);
        expect(data['openingGuide'], scenario.source['opening_scene']);
        expect(data['cast'], hasLength(scenario.actors.length));
        expect(request.messages.last.text, build().messages.last.text);
        expect(canonicalJson(initial.toJson()), snapshot);
        expect(canonicalJson(scenario.toJson()), definition);
      });
    }
  }
}
