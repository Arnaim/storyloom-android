import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyloom/data/arcanum_academy.dart';
import 'package:storyloom/data/database.dart';
import 'package:storyloom/data/seed_scenarios.dart';
import 'package:storyloom/models/scenario.dart';
import 'package:storyloom/models/story.dart';

void main() {
  late Directory temp;
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    temp = await Directory.systemTemp.createTemp('arcanum_seed_test_');
    await databaseFactory.setDatabasesPath(temp.path);
  });
  tearDownAll(() async {
    final db = await AppDatabase.instance.db;
    await db.close();
    await temp.delete(recursive: true);
  });

  test('author supplied opening and exact 11 cast identities', () {
    final scenario = Scenario.fromJson(ArcanumAcademy.seed);
    expect(scenario.title, 'Arcanum Academy');
    expect(scenario.openingScene, ArcanumAcademy.opening);
    expect(scenario.openingScene, startsWith('The letter arrived two months ago.'));
    expect(scenario.openingScene, endsWith('"I\'m Elena. What\'s your name?"'));
    expect(scenario.openingScene, contains('September 7th, 2026. Monday. 11:15 AM'));
    expect(scenario.npcs.map((n) => n['name']), [
      'Valeria Belmont', 'Sera Wells', 'Kira Vex', 'Elena Luminaris',
      'Rhea Scorched', 'Terra Blackwood', 'Lune Starweaver', 'Mira Frost',
      'Flynn Ashwood', 'Cassius Ashenford', 'Matthias Stone',
    ]);
    expect(scenario.npcs.every((n) => (n['age'] as int) >= 19), isTrue);
    expect(scenario.npcs.where((n) => n['age'] == 20).length, 3);
    expect(scenario.npcs.map((n) => n['image']).toSet().length, 11);
    expect(scenario.locations.length, 8);
    expect(SeedScenarios.all.length, 16);
    expect(ArcanumAcademy.isUpdated(scenario.toJson()), isTrue);
  });

  test('portrait selection follows exact speakers, not prose mentions', () {
    expect(ArcanumAcademy.speakerFor(ArcanumAcademy.opening), 'Elena Luminaris');
    expect(ArcanumAcademy.speakerFor('Elena: "Hello."\nKira Vex: "Move."'), 'Kira Vex');
    expect(ArcanumAcademy.speakerFor('**Sera Wells**: "Hello."'), 'Sera Wells');
    expect(ArcanumAcademy.speakerFor('Elena: "Hi."\nUnknown guard: "Wait."'), isNull);
    expect(ArcanumAcademy.speakerFor('Elena and Sera walk to the library.'), isNull);
    expect(ArcanumAcademy.portrait('Valeria'), 'assets/storyyou/arcanum/portrait_valeria.webp');
    expect(ArcanumAcademy.portrait('Unknown'), isNull);
    expect(ArcanumAcademy.scenery('Grand Library'), 'assets/storyyou/arcanum/bg_library.webp');
    expect(ArcanumAcademy.scenery('Arcanum Express'), isNull);
  });

  test('fresh install and content update keep existing adventures and other seeds', () async {
    final store = AppDatabase.instance;
    final db = await store.db;
    await store.seedIfEmpty();
    final all = await store.listScenarios();
    expect(all.length, 16);
    final original = all.singleWhere((s) => s.title == 'Arcanum Academy');
    expect(original.seedVersion, 4);
    final unrelated = all.where((s) => s.id != original.id).map((s) => s.id).toSet();

    // Simulate an older saved scenario still used by a real adventure.
    await db.update('scenarios', {
      'seed_version': 3,
      'opening_scene': 'Old saved opening.',
    }, where: 'id = ?', whereArgs: [original.id]);
    final storyId = await store.createStory(Story(
      title: 'Existing adventure',
      scenarioId: original.id,
    ));
    await store.seedIfEmpty();
    await store.seedIfEmpty(); // idempotent even after app relaunch
    final after = await store.listScenarios();
    final updated = after.singleWhere((s) => s.title == 'Arcanum Academy' && s.isSample);
    expect(updated.seedVersion, 4);
    expect(updated.openingScene, ArcanumAcademy.opening);
    expect(updated.id, isNot(original.id));
    expect((await store.getScenario(original.id))!.openingScene, 'Old saved opening.');
    expect((await store.getStory(storyId))!.scenarioId, original.id);
    expect(after.where((s) => unrelated.contains(s.id)).length, unrelated.length);
  });
}
