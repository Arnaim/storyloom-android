import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:storyloom/data/arcanum_academy.dart';
import 'package:storyloom/data/database.dart';
import 'package:storyloom/data/settings.dart';
import 'package:storyloom/engine/gemini_api.dart';
import 'package:storyloom/engine/prompt_builder.dart';
import 'package:storyloom/engine/story_engine.dart';
import 'package:storyloom/models/analysis.dart';

class _FakeGemini extends GeminiService {
  _FakeGemini(AppSettings settings) : super(settings: settings);

  String next = 'Elena: "Thanks."';
  bool fail = false;
  int calls = 0;
  String lastPrompt = '';

  @override
  Stream<String> generateNarrative(PromptBundle bundle) async* {
    calls++;
    lastPrompt = bundle.userMessage();
    if (fail) throw StateError('Simulated network failure');
    yield next;
  }

  @override
  Future<TurnAnalysis> analyzeTurn(String scene, String narrative) async {
    if (narrative == ArcanumAcademy.opening) return TurnAnalysis();
    if (narrative.contains('Thanks')) {
      return TurnAnalysis(npcUpdates: const [
        NpcUpdate(name: 'Elena', relationshipDelta: 20,
            romanceDelta: 10, romanceEvidence: 'A genuine connection.'),
      ], memoryCandidates: ['Elena remembers the thanks.']);
    }
    return TurnAnalysis();
  }

  @override
  Future<String> summarizeStory(String oldSummary, String recentText) async => recentText;
}

void main() {
  late Directory temp;
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    temp = await Directory.systemTemp.createTemp('storyyou_timeline_test_');
    await databaseFactory.setDatabasesPath(temp.path);
  });
  tearDownAll(() async {
    await (await AppDatabase.instance.db).close();
    await temp.delete(recursive: true);
  });

  test('replacement, failed generation, and pure rewind preserve canon and scores', () async {
    final db = AppDatabase.instance;
    await db.seedIfEmpty();
    final scenario = (await db.getScenarioByTitle('Arcanum Academy'))!;
    final settings = AppSettings(summarizeEveryTurns: 100);
    final ai = _FakeGemini(settings);
    final engine = StoryEngine(settings: settings, gemini: ai);
    final id = await engine.createStory(scenario, null);
    final opening = await engine.generateOpening(id);
    expect(opening.activeContent, ArcanumAcademy.opening);
    expect((await db.getStory(id))!.lastMessageSeq, opening.seq);
    final initial = (await db.npcsForStory(id)).singleWhere((n) => n.name == 'Elena Luminaris');
    final start = initial.relationshipValue;

    final first = await engine.runTurn(id, 'Hello Elena.');
    final second = await engine.runTurn(id, 'I will help.');
    final elena = (await db.npcsForStory(id)).singleWhere((n) => n.name == 'Elena Luminaris');
    expect(elena.relationshipValue, start + 40);
    expect(second.systemMessages.where((m) => m.isRelationshipNotice), isEmpty);
    final originalMessages = await db.messagesForStory(id);
    expect(originalMessages.map((m) => m.seq), [1, 2, 3, 4, 5]);
    expect(originalMessages.where((m) => m.isUser).map((m) => m.content),
        ['Hello Elena.', 'I will help.']);
    expect((await db.getStory(id))!.lastMessageSeq, second.assistantMessage.seq);
    expect((await db.getStory(id))!.turnCount, 2);
    final before = originalMessages.map((m) => m.activeContent).toList();
    ai.fail = true;
    await expectLater(engine.regenerate(id), throwsStateError);
    expect((await db.messagesForStory(id)).map((m) => m.activeContent), before);
    expect((await db.npcsForStory(id)).singleWhere((n) => n.name == 'Elena Luminaris').relationshipValue, start + 40);

    ai.fail = false;
    ai.next = 'Elena: "Okay."';
    final regenerated = await engine.regenerate(id);
    expect(regenerated.assistantMessage.activeContent, ai.next);
    expect((await db.npcsForStory(id)).singleWhere((n) => n.name == 'Elena Luminaris').relationshipValue, start + 20);

    final edited = await engine.editMessage(id, regenerated.assistantMessage.seq, 'Elena: "I understand."');
    expect(edited.assistantMessage.activeContent, 'Elena: "I understand."');
    expect((await db.messagesForStory(id)).last.activeContent, 'Elena: "I understand."');
    final retained = await db.messagesForStory(id);
    expect(retained.where((m) => m.isUser).map((m) => m.content),
        ['Hello Elena.', 'I will help.']);
    expect((await db.getStory(id))!.turnCount, 2);
    final user = retained.firstWhere((m) => m.isUser);
    ai.next = 'Elena: "I see."';
    await engine.editMessage(id, user.seq, '*I wave quietly.*');
    final messages = await db.messagesForStory(id);
    expect(messages.where((m) => m.isUser).single.isUserAction, true);
    expect(messages.where((m) => m.isUser).single.content, 'I wave quietly.');
    expect(ai.lastPrompt, contains('[ACTION] I wave quietly.'));
    expect((await db.npcsForStory(id)).singleWhere((n) => n.name == 'Elena Luminaris').relationshipValue, start);
    expect(await db.memoriesForStory(id), isEmpty);
    expect(messages.map((m) => m.seq), [1, 2, 3]);
    expect((await db.getStory(id))!.turnCount, 1);
    final calls = ai.calls;
    await engine.rewindOnly(id, opening.seq);
    expect(ai.calls, calls);
    expect((await db.messagesForStory(id)).last.activeContent, ArcanumAcademy.opening);
    expect((await db.getStory(id))!.lastMessageSeq, opening.seq);
    expect(first.assistantMessage.seq, greaterThan(opening.seq));
  });
}
