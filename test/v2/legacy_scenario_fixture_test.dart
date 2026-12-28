import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/data/seed_scenarios.dart';
import 'package:storyloom/models/scenario.dart';

void main() {
  group('Legacy content baseline', () {
    test('every bundled scenario has a distinct title and opening', () {
      final titles = <String>{};
      expect(SeedScenarios.all, isNotEmpty);
      for (final raw in SeedScenarios.all) {
        final scenario = Scenario.fromJson(raw);
        expect(scenario.title.trim(), isNotEmpty);
        expect(titles.add(scenario.title.trim().toLowerCase()), isTrue,
            reason: scenario.title);
        expect(scenario.openingScene.trim(), isNotEmpty,
            reason: scenario.title);
      }
    });

    test('every bundled scenario survives legacy model JSON round trip', () {
      for (final raw in SeedScenarios.all) {
        final scenario = Scenario.fromJson(raw);
        final encoded = jsonEncode(scenario.toJson());
        final restored =
            Scenario.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
        expect(restored.toJson(), equals(scenario.toJson()),
            reason: scenario.title);
        expect(restored.contentRating, scenario.contentRating);
        expect(restored.rpgEnabled, scenario.rpgEnabled);
      }
    });
  });
}
