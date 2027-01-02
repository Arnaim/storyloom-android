import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/settings.dart';
import '../models/analysis.dart';
import '../models/character.dart';
import '../models/scenario.dart';
import '../models/story.dart';
import 'gemini_api.dart';
import 'memory.dart' as mem;
import 'prompt_builder.dart';
import 'world_state.dart';

/// Result of one completed turn.
class TurnResult {
  TurnResult({
    this.userMessage,
    required this.assistantMessage,
    required this.systemMessages,
    required this.analysisOk,
  });

  final StoryMessage? userMessage;
  final StoryMessage assistantMessage;
  final List<StoryMessage> systemMessages;
  final bool analysisOk;
}

typedef _Timeline = ({
  Story story,
  Scenario scenario,
  List<StoryMessage> prior,
  Map<String, dynamic> snapshot,
});

/// Port of `story_service.py`: turn pipeline, opening generation, analysis
/// application, and periodic summarization. It owns the DB + Gemini service.
class StoryEngine {
  StoryEngine({required AppSettings settings, GeminiService? gemini})
      : settings = settings,
        gemini = gemini ?? GeminiService(settings: settings);

  final GeminiService gemini;
  AppSettings settings;

  final AppDatabase _db = AppDatabase.instance;

  // ------------------------------------------------------------------- //
  // Story lifecycle
  // ------------------------------------------------------------------- //
  Future<int> createStory(Scenario scenario, Character? character,
      {String? title}) async {
    final state = defaultState(scenario, character);
    final story = Story(
      title: title?.trim().isNotEmpty ?? false
          ? title!.trim()
          : '${scenario.title} — ${character != null && character.name.trim().isNotEmpty ? character.name : 'Adventure'}',
      scenarioId: scenario.id,
      character: character?.isBlank == true ? null : character,
      currentState: state,
      coverArt: scenario.coverArt,
      scenarioTitle: scenario.title,
      scenarioData: scenario.toJson(),
    );
    final id = await _db.createStory(story);

    await _seedScenarioCast(id, scenario);
    await _saveWorldSnapshot(id, 0);
    await _db.incrementScenarioPlayCount(scenario.id);
    return id;
  }

  /// Generate + persist the opening narration (with suggestions when possible).
  Future<StoryMessage> generateOpening(int storyId) async {
    final story = await _db.getStory(storyId);
    final scenario = await _resolveScenario(story!);
    if (scenario == null) throw StateError('Scenario missing for story $storyId');

    final npcs = await _db.npcsForStory(storyId);
    final prompt = openingUserMessage(
      scenario,
      buildPlayer(scenario, story.character, story.currentState),
      npcContext: buildNpcs(npcs, arcanum: scenario.title == 'Arcanum Academy' && scenario.seedVersion == 4),
      state: story.currentState,
    );
    final systemPrompt = buildSystemPrompt(scenario, useKaomoji: settings.useKaomoji);
    // This supplied opening is authored text, not a request for an AI rewrite.
    // Keep the original analysis, persistence, restart and all later turns.
    final opening = scenario.title == 'Arcanum Academy' && scenario.seedVersion == 4
        ? scenario.openingScene
        : (await gemini.generateOpening(prompt, systemPrompt: systemPrompt)).trim();

    final seq = story.lastMessageSeq + 1;
    final accepted = story.copyWith(lastMessageSeq: seq);
    await _db.updateStory(accepted);
    final msgId = await _db.insertMessage(StoryMessage(
      storyId: storyId,
      seq: seq,
      role: 'assistant',
      kind: 'narration',
      content: opening,
      variants: [opening],
    ));
    var msg = StoryMessage(
      id: msgId,
      storyId: storyId,
      seq: seq,
      role: 'assistant',
      kind: 'narration',
      content: opening,
      variants: [opening],
    );

    final analysis = await _safeAnalyze(accepted, opening);
    if (analysis != null) {
      await applyAnalysisToWorld(accepted, analysis);
      msg = _withSuggestions(msg, analysis);
      await _db.updateMessageField(msg.id, suggest: msg.suggestions);
    }
    await _saveWorldSnapshot(storyId, seq);
    return msg;
  }

  // ------------------------------------------------------------------- //
  // Turn pipeline
  // ------------------------------------------------------------------- //
  Future<TurnResult> runTurn(
    int storyId,
    String actionText, {
    bool isContinue = false,
    bool isAction = false,
    void Function(String delta)? onChunk,
  }) async {
    final story = await _db.getStory(storyId);
    if (story == null) throw StateError('Story $storyId not found');
    final scenario = await _resolveScenario(story);
    if (scenario == null) throw StateError('Scenario missing for story ${story.scenarioId}');

    // Persist the player's action. *Asterisk-wrapped* input is a narrated
    // action even when the caller did not set [isAction] explicitly.
    StoryMessage? userMsg;
    int currentSeq = story.lastMessageSeq;
    final actionFlag = isAction || StoryMessage.isActionSyntax(actionText);
    final cleanAction = StoryMessage.stripActionSyntax(actionText);
    if (!isContinue) {
      currentSeq += 1;
      userMsg = StoryMessage(
        storyId: storyId,
        seq: currentSeq,
        role: 'user',
        kind: actionFlag ? 'action' : 'speech',
        content: cleanAction,
      );
      await _db.updateStory(story.copyWith(lastMessageSeq: currentSeq));
      await _db.insertMessage(userMsg);
    }

    final bundle = await _buildBundle(scenario, story,
        actionText: cleanAction,
        isContinue: isContinue,
        isAction: actionFlag);

    final buffer = StringBuffer();
    await for (final part in gemini.generateNarrative(bundle)) {
      buffer.write(part);
      onChunk?.call(part);
    }
    final narrative = buffer.toString().trim();

    // Persist the assistant narrative.
    currentSeq += 1;
    final nextSeq = currentSeq;
    final assistantId = await _db.insertMessage(StoryMessage(
      storyId: storyId,
      seq: nextSeq,
      role: 'assistant',
      kind: 'narration',
      content: narrative,
      variants: [narrative],
    ));
    final refreshed = await _db.getStory(storyId);
    // Analyze the accepted narration's state, never the pre-narration row.
    // Otherwise analysis writes an older sequence back and the next player
    // message collides with the existing narration's unique sequence.
    final accepted = refreshed!.copyWith(
      lastMessageSeq: nextSeq,
      turnCount: refreshed.turnCount + 1,
      status: 'active',
    );
    await _db.updateStory(accepted);

    // Analysis (soft-fail) + apply + summarize.
    List<StoryMessage> systemMsgs = const [];
    var analysisOk = false;
    var finalMsg = StoryMessage(
      id: assistantId,
      storyId: storyId,
      seq: nextSeq,
      role: 'assistant',
      kind: 'narration',
      content: narrative,
      variants: [narrative],
    );
    if (settings.autoMemory) {
      final analysis = await _safeAnalyze(accepted, narrative);
      if (analysis != null) {
        analysisOk = true;
        finalMsg = _withSuggestions(finalMsg, analysis);
        await _db.updateMessageField(finalMsg.id, suggest: finalMsg.suggestions);
        systemMsgs = await applyAnalysisToWorld(accepted, analysis);
        await _maybeSummarize(accepted);
      }
    }
    await _db.touchPlayed(storyId);

    await _saveWorldSnapshot(storyId, nextSeq);

    return TurnResult(
      userMessage: userMsg,
      assistantMessage: finalMsg,
      systemMessages: systemMsgs,
      analysisOk: analysisOk,
    );
  }

  Future<TurnResult> regenerate(int storyId, {
    void Function(String delta)? onChunk,
  }) async {
    final messages = await _db.messagesForStory(storyId);
    final narrations = messages.where(_isNarration).toList();
    if (narrations.isEmpty) {
      throw const AiException('There is nothing to regenerate yet.', retryable: false);
    }
    final target = narrations.last;
    final timeline = await _prepareTimeline(storyId, target.seq - 1);
    String narrative;
    if (target.seq == 1) {
      final scenario = timeline.scenario;
      final npcs = _snapshotNpcs(timeline.snapshot);
      // Reset the exact authored Arcanum opening, not an AI rewrite.
      narrative = scenario.title == 'Arcanum Academy' && scenario.seedVersion == 4
          ? scenario.openingScene
          : await gemini.generateOpening(
              openingUserMessage(scenario,
                buildPlayer(scenario, timeline.story.character, timeline.story.currentState),
                npcContext: buildNpcs(npcs), state: timeline.story.currentState),
              systemPrompt: buildSystemPrompt(scenario, useKaomoji: settings.useKaomoji));
      onChunk?.call(narrative);
    } else {
      final last = timeline.prior.where((m) => !m.isSystem).lastOrNull;
      narrative = await _generateReplacement(timeline,
          action: last?.isUser == true ? last : null, onChunk: onChunk);
    }
    return _acceptReplacement(timeline, narrative);
  }

  /// Restart story from the beginning: wipe ALL world data (messages, NPCs,
  /// quests, inventory, memories, snapshots), reset state, re-seed the scenario
  /// cast, and generate a fresh opening.
  Future<StoryMessage> restartStory(int storyId) async {
    final story = await _db.getStory(storyId);
    if (story == null) throw StateError('Story $storyId not found');
    final scenario = await _resolveScenario(story);
    if (scenario == null) throw StateError('Scenario missing for story $storyId');

    // Delete all messages and world data for this story
    await _db.deleteAllMessages(storyId);
    await _db.deleteWorldData(storyId);

    // Reset story state to initial
    final initialState = defaultState(scenario, story.character);
    await _db.updateStory(story.copyWith(
      lastMessageSeq: 0,
      turnCount: 0,
      currentState: initialState,
      status: 'active',
    ));

    // Bring back the scenario's starting cast
    await _seedScenarioCast(storyId, scenario);
    await _saveWorldSnapshot(storyId, 0);

    // Generate new opening
    return generateOpening(storyId);
  }

  /// Inserts the scenario's NPC templates as the story's starting cast.
  Future<void> _seedScenarioCast(int storyId, Scenario scenario) async {
    for (final npc in _scenarioCast(storyId, scenario)) {
      await _db.upsertNpc(npc);
    }
  }

  List<StoryNPC> _scenarioCast(int storyId, Scenario scenario) {
    final cast = <StoryNPC>[];
    for (final tpl in scenario.npcs) {
      final name = ((tpl['name'] as String?) ?? 'Unnamed').trim();
      if (name.isEmpty) continue;
      final details = <String, dynamic>{};
      for (final key in [
        'description', 'personality', 'background', 'goals',
        'fears', 'knowledge', 'secrets',
        'backstory_hook', 'profession_class', 'speech_style',
      ]) {
        final v = tpl[key];
        if (v != null && v.toString().trim().isNotEmpty) details[key] = v.toString();
      }
      for (final key in ['gender', 'age', 'romance_eligible']) {
        if (tpl.containsKey(key)) details[key] = tpl[key];
      }
      cast.add(StoryNPC(
        storyId: storyId,
        name: name.length > 120 ? name.substring(0, 120) : name,
        details: details,
        relationshipValue: (tpl['relationship'] as num?)?.toDouble() ?? 0,
      ));
    }
    return cast;
  }

  static bool _isNarration(StoryMessage m) =>
      !m.isUser && !m.isSystem && m.kind == 'narration';

  List<StoryNPC> _snapshotNpcs(Map<String, dynamic> snapshot) =>
      (snapshot['npcs'] as List).whereType<Map>().map((n) =>
          StoryNPC.fromJson(Map<String, dynamic>.from(n))).toList();

  /// Prepare and validate before deleting anything. Old checkpoints without
  /// memory snapshots are reconstructed from their retained, earlier facts.
  Future<_Timeline> _prepareTimeline(int storyId, int cutoff) async {
    final story = await _db.getStory(storyId);
    if (story == null) throw StateError('Story $storyId not found');
    final scenario = await _resolveScenario(story);
    if (scenario == null) throw StateError('Scenario missing for story $storyId');
    if (cutoff < 0 || cutoff > story.lastMessageSeq) {
      throw const AiException('Invalid story checkpoint.', retryable: false);
    }
    final prior = await _db.messagesBeforeSeq(storyId, cutoff);
    final narrations = prior.where(_isNarration).toList();
    final expected = narrations.isEmpty ? 0 : narrations.last.seq;
    var snapshot = await _db.worldSnapshotAt(storyId, cutoff);
    if (expected == 0 && snapshot == null) {
      snapshot = {
        'state': defaultState(scenario, story.character),
        'npcs': _scenarioCast(storyId, scenario).map((n) => n.toJson()).toList(),
        'quests': <Map<String, dynamic>>[],
        'items': <Map<String, dynamic>>[],
        'memories': <Map<String, dynamic>>[],
        'npc_memories': <Map<String, dynamic>>[],
        '_checkpoint_seq': 0,
      };
    }
    if (snapshot == null || snapshot['_checkpoint_seq'] != expected ||
        snapshot['state'] is! Map || snapshot['npcs'] is! List) {
      throw const AiException(
          'This older scene has no matching saved checkpoint. Your current story was not changed.',
          retryable: false);
    }
    // v1.8.x checkpoints did not record active memory flags. Restore only
    // pre-checkpoint facts and the newest eligible summary, never future facts.
    if (snapshot['memories'] is! List) {
      final old = (await _db.memoriesForStory(storyId, activeOnly: false))
          .where((m) => m.createdSeq <= expected).toList();
      final summaries = old.where((m) => m.kind == 'summary').toList()
        ..sort((a, b) => b.id.compareTo(a.id));
      final facts = old.where((m) => m.kind == 'fact').toList()
        ..sort((a, b) {
          final cmp = b.importance.compareTo(a.importance);
          return cmp != 0 ? cmp : b.id.compareTo(a.id);
        });
      final active = <int>{...facts.take(mem.maxPinned).map((m) => m.id),
        if (summaries.isNotEmpty) summaries.first.id};
      snapshot['memories'] = old.map((m) => {
        ...m.toJson(), 'active': active.contains(m.id) ? 1 : 0,
      }).toList();
    }
    if (snapshot['npc_memories'] is! List) {
      final old = (await _db.npcMemoriesForStory(storyId, activeOnly: false))
          .where((m) => m.createdSeq <= expected).toList()
        ..sort((a, b) {
          final cmp = b.importance.compareTo(a.importance);
          return cmp != 0 ? cmp : b.id.compareTo(a.id);
        });
      final counts = <String, int>{};
      snapshot['npc_memories'] = old.map((m) {
        final name = m.npcName.toLowerCase();
        final count = (counts[name] ?? 0) + 1;
        counts[name] = count;
        return {...m.toJson(), 'active': count <= mem.maxNpcMemoriesPerNpc ? 1 : 0};
      }).toList();
    }
    final rewound = story.copyWith(
      lastMessageSeq: cutoff,
      turnCount: (narrations.length - 1).clamp(0, 1 << 30),
      currentState: Map<String, dynamic>.from(snapshot['state'] as Map),
      status: 'active',
    );
    return (story: rewound, scenario: scenario, prior: prior, snapshot: snapshot);
  }

  /// A pure rewind does not invent a new reply or make an AI request.
  Future<void> rewindOnly(int storyId, int cutoff) async {
    final timeline = await _prepareTimeline(storyId, cutoff);
    await _db.replaceTimeline(timeline.story, cutoff, timeline.snapshot, const []);
  }

  StoryMessage _replacementUser(_Timeline timeline, String text, {bool isAction = false}) {
    final clean = StoryMessage.stripActionSyntax(text);
    if (clean.isEmpty) {
      throw const AiException('A message cannot be empty.', retryable: false);
    }
    return StoryMessage(
      storyId: timeline.story.id,
      seq: timeline.story.lastMessageSeq + 1,
      role: 'user',
      kind: isAction || StoryMessage.isActionSyntax(text) ? 'action' : 'speech',
      content: clean,
    );
  }

  /// Generate against the earlier checkpoint before committing any mutation.
  Future<String> _generateReplacement(_Timeline timeline, {
    StoryMessage? action, bool appendAction = false,
    void Function(String delta)? onChunk,
  }) async {
    final prior = [...timeline.prior, if (appendAction && action != null) action]
        .where((m) => !m.isRelationshipNotice).toList();
    final limit = settings.contextMessages.clamp(1, 100);
    final recent = prior.length > limit ? prior.sublist(prior.length - limit) : prior;
    final memories = (timeline.snapshot['memories'] as List).whereType<Map>()
        .map((m) => Memory.fromJson(Map<String, dynamic>.from(m)))
        .where((m) => m.active).toList();
    final npcMemories = (timeline.snapshot['npc_memories'] as List).whereType<Map>()
        .map((m) => NPCMemory.fromJson(Map<String, dynamic>.from(m)))
        .where((m) => m.active).toList();
    final bundle = PromptBundle(
      system: buildSystemPrompt(timeline.scenario, useKaomoji: settings.useKaomoji),
      scenario: timeline.scenario,
      character: timeline.story.character,
      state: timeline.story.currentState,
      npcs: _snapshotNpcs(timeline.snapshot),
      memories: memories,
      npcMemories: npcMemories,
      recent: recent,
      actionText: action?.content,
      actionIsAction: action?.isUserAction ?? false,
      isContinue: action == null,
      useKaomoji: settings.useKaomoji,
    );
    final buffer = StringBuffer();
    await for (final part in gemini.generateNarrative(bundle)) {
      buffer.write(part);
      onChunk?.call(part);
    }
    return buffer.toString().trim();
  }

  /// Commit a single accepted narration and analyze it once. Prior world
  /// state, NPC scores, and memory flags are restored before applying deltas.
  Future<TurnResult> _acceptReplacement(_Timeline timeline, String text, {
    StoryMessage? user,
  }) async {
    final narrative = text.trim();
    if (narrative.isEmpty) {
      throw const AiException('The replacement was empty. Nothing was changed.', retryable: false);
    }
    final cutoff = timeline.story.lastMessageSeq;
    final seq = cutoff + (user == null ? 1 : 2);
    final assistant = StoryMessage(storyId: timeline.story.id, seq: seq,
      role: 'assistant', kind: 'narration', content: narrative, variants: [narrative]);
    final updated = timeline.story.copyWith(
      lastMessageSeq: seq,
      turnCount: timeline.story.turnCount + (timeline.prior.any(_isNarration) ? 1 : 0),
    );
    final ids = await _db.replaceTimeline(updated, cutoff, timeline.snapshot,
        [if (user != null) user, assistant]);
    var finalMsg = StoryMessage(id: ids.last, storyId: updated.id, seq: seq,
        role: 'assistant', kind: 'narration', content: narrative, variants: [narrative]);
    var analysisOk = false;
    List<StoryMessage> systemMessages = const [];
    if (settings.autoMemory || seq == 1) {
      final analysis = await _safeAnalyze(updated, narrative);
      if (analysis != null) {
        analysisOk = true;
        finalMsg = _withSuggestions(finalMsg, analysis);
        await _db.updateMessageField(finalMsg.id, suggest: finalMsg.suggestions);
        systemMessages = await applyAnalysisToWorld(updated, analysis);
        if (seq != 1) await _maybeSummarize(updated);
      }
    }
    await _db.touchPlayed(updated.id);
    await _saveWorldSnapshot(updated.id, seq);
    return TurnResult(userMessage: user, assistantMessage: finalMsg,
        systemMessages: systemMessages, analysisOk: analysisOk);
  }

  /// An edited player action gets a fresh response. An edited AI reply is
  /// preserved literally and reanalyzed rather than silently regenerated.
  Future<TurnResult> editMessage(int storyId, int seq, String text, {
    void Function(String delta)? onChunk,
  }) async {
    final messages = await _db.messagesForStory(storyId);
    final target = messages.where((m) => m.seq == seq).firstOrNull;
    if (target == null || target.isSystem || (!target.isUser && !_isNarration(target))) {
      throw const AiException('This message cannot be edited.', retryable: false);
    }
    final timeline = await _prepareTimeline(storyId, seq - 1);
    if (target.isUser) {
      final user = _replacementUser(timeline, text);
      final narrative = await _generateReplacement(timeline, action: user,
          appendAction: true, onChunk: onChunk);
      return _acceptReplacement(timeline, narrative, user: user);
    }
    return _acceptReplacement(timeline, text);
  }

  Future<TurnResult> rewindTo(int storyId, int targetSeq, String actionText, {
    bool isAction = false, void Function(String delta)? onChunk,
  }) async {
    final timeline = await _prepareTimeline(storyId, targetSeq);
    final user = actionText.trim().isEmpty
        ? null : _replacementUser(timeline, actionText, isAction: isAction);
    final narrative = await _generateReplacement(timeline, action: user,
        appendAction: user != null, onChunk: onChunk);
    return _acceptReplacement(timeline, narrative, user: user);
  }

  /// Captures the complete world (state map + NPCs + quests + items) after the
  /// turn ending at [seq], so rewinds can restore it exactly.
  Future<void> _saveWorldSnapshot(int storyId, int seq) async {
    try {
      final story = await _db.getStory(storyId);
      if (story == null) return;
      final npcs = await _db.npcsForStory(storyId);
      final quests = await _db.questsForStory(storyId);
      final items = await _db.inventoryForStory(storyId);
      final memories = await _db.memoriesForStory(storyId, activeOnly: false);
      final npcMemories = await _db.npcMemoriesForStory(storyId, activeOnly: false);
      await _db.saveWorldSnapshot(storyId, seq, {
        'state': story.currentState,
        'npcs': npcs.map((n) => n.toJson()).toList(),
        'quests': quests.map((q) => q.toJson()).toList(),
        'items': items.map((i) => i.toJson()).toList(),
        'memories': memories.map((m) => m.toJson()).toList(),
        'npc_memories': npcMemories.map((m) => m.toJson()).toList(),
      });
    } catch (e) {
      debugPrint('Snapshot skipped for story $storyId: $e');
    }
  }

  /// Resolves a scenario for a story with multiple fallback strategies so that
  /// app updates (seed renumbering, scenario removal) don't orphan existing
  /// stories. Returns null only when every strategy fails.
  Future<Scenario?> _resolveScenario(Story story) async {
    // 1. Direct ID lookup (the common case).
    var scenario = await _db.getScenario(story.scenarioId);
    if (scenario != null) return scenario;

    // 2. Title-based lookup — handles seed renumbering.
    if (story.scenarioTitle != null && story.scenarioTitle!.isNotEmpty) {
      scenario = await _db.getScenarioByTitle(story.scenarioTitle!);
      if (scenario != null) return scenario;
    }

    // 3. Embedded full scenario data — survives complete scenario removal.
    if (story.scenarioData != null) {
      return Scenario.fromJson(Map<String, dynamic>.from(story.scenarioData!));
    }

    return null;
  }

  Future<PromptBundle> _buildBundle(Scenario scenario, Story story,
      {String? actionText, bool isContinue = false, bool isAction = false}) async {
    final npcs = await _db.npcsForStory(story.id);
    final memories = await _db.memoriesForStory(story.id);
    final npcMemories = await _db.npcMemoriesForStory(story.id);
    final recent = await _db.messagesForStory(story.id, limit: settings.contextMessages);
    return PromptBundle(
      system: buildSystemPrompt(scenario, useKaomoji: settings.useKaomoji),
      scenario: scenario,
      character: story.character,
      state: story.currentState,
      npcs: npcs,
      memories: memories,
      recent: recent,
      actionText: actionText,
      isContinue: isContinue,
      actionIsAction: isAction,
      npcMemories: npcMemories,
      useKaomoji: settings.useKaomoji,
    );
  }

  // ------------------------------------------------------------------- //
  // Analysis application
  // ------------------------------------------------------------------- //
  Future<TurnAnalysis?> _safeAnalyze(Story story, String narrative) async {
    try {
      final recent =
          await _db.messagesForStory(story.id, limit: settings.contextMessages);
      final npcs = await _db.npcsForStory(story.id);
      final scenario = await _resolveScenario(story);
      final arcanum = scenario?.title == 'Arcanum Academy' && scenario?.seedVersion == 4;
      final scene = '${buildNpcs(npcs, arcanum: arcanum)}\n\n${buildScene(recent)}';
      return await gemini.analyzeTurn(scene, narrative);
    } catch (e) {
      debugPrint('Analysis skipped for story ${story.id}: $e');
      return null;
    }
  }

  Future<List<StoryMessage>> applyAnalysisToWorld(
      Story story, TurnAnalysis analysis) async {
    final notes = <(String, String)>[];
    final state = Map<String, dynamic>.from(story.currentState);
    final derived = applyAnalysis(state, analysis);
    story = story.copyWith(currentState: state);
    await _db.updateStory(story);

    notes.addAll(
        derived.map((n) => (n.startsWith('Entered:') ? 'location' : 'event', n)).toList());

    final npcs = await _db.npcsForStory(story.id);
    final scenario = await _resolveScenario(story);
    final arcanum = scenario?.title == 'Arcanum Academy' && scenario?.seedVersion == 4;
    final updatedNames = <String>{};
    for (final u in analysis.npcUpdates) {
      final name = u.name.trim().toLowerCase();
      if (name.isEmpty) continue;
      final exact = npcs.where((n) => n.name.toLowerCase() == name).toList();
      final aliases = npcs.where((n) => n.name.toLowerCase().split(' ').first == name).toList();
      if (exact.isEmpty && aliases.length > 1) continue;
      var npc = exact.isNotEmpty ? exact.first : aliases.length == 1 ? aliases.first : null;
      if (npc == null) {
        npc = StoryNPC(storyId: story.id,
            name: u.name.length > 120 ? u.name.substring(0, 120) : u.name);
        npcs.add(npc);
      }
      if (!updatedNames.add(npc.name.trim().toLowerCase())) continue;
      final progress = npc.relationshipProgress(arcanum: arcanum).apply(
        trustDelta: u.relationshipDelta,
        romanceDelta: (u.romanceEvidence?.trim().isNotEmpty ?? false)
            ? u.romanceDelta : 0,
      );
      npc = StoryNPC(
        id: npc.id,
        storyId: npc.storyId,
        name: npc.name,
        details: progress.saveDetails(npc.details),
        relationshipValue: progress.trust,
        image: npc.image,
        emotionalState: u.emotionalState != null
            ? (u.emotionalState!.length > 120 ? u.emotionalState!.substring(0, 120) : u.emotionalState!)
            : npc.emotionalState,
        status: u.status != null
            ? (u.status!.length > 40 ? u.status!.substring(0, 40) : u.status!)
            : npc.status,
        location: u.location != null
            ? (u.location!.length > 200 ? u.location!.substring(0, 200) : u.location!)
            : npc.location,
      );
      await _db.upsertNpc(npc);
    }

    final quests = await _db.questsForStory(story.id);
    for (final q in analysis.questUpdates) {
      if (q.title.trim().isEmpty) continue;
      var quest = _db.findQuest(quests, q.title);
      if (quest == null) {
        if (q.status == 'active') {
          quest = Quest(
            storyId: story.id,
            title: q.title.length > 200 ? q.title.substring(0, 200) : q.title,
            description: q.description ?? '',
            status: q.status,
            createdSeq: story.lastMessageSeq,
          );
          quests.add(quest);
          notes.add(('quest', 'New quest: ${q.title}'));
        }
      } else {
        final verb = q.status == 'completed'
            ? 'completed'
            : q.status == 'failed'
                ? 'failed'
                : 'updated';
        if (quest.status != q.status) {
          notes.add(('quest', 'Quest $verb: ${q.title}'));
        }
        quest = Quest(
          id: quest.id,
          storyId: quest.storyId,
          title: quest.title,
          description: q.description != null &&
                  q.description!.isNotEmpty &&
                  q.status == 'active'
              ? q.description!
              : quest.description,
          status: q.status,
          createdSeq: quest.createdSeq,
        );
      }
      if (quest != null) await _db.upsertQuest(quest);
    }

    final inventory = await _db.inventoryForStory(story.id);
    for (final item in analysis.inventoryUpdates) {
      if (item.name.trim().isEmpty) continue;
      var row = _db.findItem(inventory, item.name);
      if (row == null) {
        if (item.quantityDelta > 0) {
          row = InventoryItem(
            storyId: story.id,
            name: item.name.length > 200 ? item.name.substring(0, 200) : item.name,
            description: item.description ?? '',
            quantity: item.quantityDelta,
          );
          inventory.add(row);
          final suffix = item.quantityDelta > 1 ? ' ×${item.quantityDelta}' : '';
          notes.add(('loot', '+ ${item.name}$suffix'));
        }
      } else {
        row = InventoryItem(
          id: row.id,
          storyId: row.storyId,
          name: row.name,
          description: row.description,
          quantity: (row.quantity + item.quantityDelta).clamp(0, 9999),
        );
      }
      if (row != null) await _db.upsertItem(row);
    }

    for (final ev in analysis.events) {
      if (ev.text.trim().isEmpty || ev.kind == 'relationship' ||
          StoryMessage.isRelationshipNoticeText(ev.text)) continue;
      notes.add((ev.kind, ev.text));
    }

    // Evaluate forks — branch the story when triggers fire.
    final forkMsg = await _checkForks(story, analysis);
    if (forkMsg != null) {
      notes.add(('event', forkMsg));
    }

    final created = <StoryMessage>[];
    final seen = <String>{};
    var cap = 6;
    for (final (kind, text) in notes) {
      if (kind == 'relationship' || StoryMessage.isRelationshipNoticeText(text)) continue;
      final key = text.toLowerCase().trim().replaceAll(RegExp(r'[.\s]+$'), '');
      if (seen.any((s) => key.contains(s) || s.contains(key))) continue;
      seen.add(key);
      final refreshedStory = await _db.getStory(story.id);
      if (refreshedStory == null) break;
      final nextSeq = refreshedStory.lastMessageSeq + 1;
      await _db.updateStory(refreshedStory.copyWith(lastMessageSeq: nextSeq));
      final id = await _db.insertMessage(StoryMessage(
        storyId: refreshedStory.id,
        seq: nextSeq,
        role: 'system',
        kind: kind,
        content: text,
      ));
      created.add(StoryMessage(
        id: id,
        storyId: refreshedStory.id,
        seq: nextSeq,
        role: 'system',
        kind: kind,
        content: text,
      ));
      cap -= 1;
      if (cap <= 0) break;
    }

    await mem.pinCandidates(story.id, story.lastMessageSeq, analysis.memoryCandidates);

    // Relationships change only on evidence, not on absence from a scene.

    // Per-NPC memory pinning — facts the model reports get pinned to
    // the relevant NPC so they resurface in future prompts.
    await _pinNpcMemories(story, analysis);

    return created;
  }

  /// Evaluates [scenario.forks] against the current world + NPC state.
  /// When a fork's triggers all match and it leads to a different branch,
  /// switches the story's branch and advances the act. Returns a system
  /// message describing the shift, or null if no fork fired.
  Future<String?> _checkForks(Story story, TurnAnalysis analysis) async {
    final scenario = await _resolveScenario(story);
    if (scenario == null || scenario.forks.isEmpty) return null;
    final state = Map<String, dynamic>.from(story.currentState);
    final currentBranch = (state['branching'] as Map?)?['branch'] as String? ?? '';
    final npcs = await _db.npcsForStory(story.id);

    for (final fork in scenario.forks) {
      if (fork.triggers.isEmpty) continue;
      final allMatch = fork.triggers.every((t) => _triggerMatches(t, state, npcs));
      if (!allMatch) continue;
      final newBranch = fork.leadsTo ?? fork.id;
      if (newBranch == currentBranch) continue;
      final newState = Map<String, dynamic>.from(state)
        ..['branching'] = Map<String, dynamic>.from(state['branching'] ?? {})
          ..['branch'] = newBranch
          ..['act'] = ((state['branching'] as Map?)?['act'] as int? ?? 1) + 1;
      await _db.updateStory(story.copyWith(currentState: newState));
      return 'The story pivots toward the "$newBranch" path.';
    }
    return null;
  }

  bool _triggerMatches(
      ForkTrigger t, Map<String, dynamic> state, List<StoryNPC> npcs) {
    switch (t.type) {
      case 'relationship':
        final npc = t.npc != null ? _db.findNpc(npcs, t.npc!) : null;
        if (npc == null) return false;
        final v = npc.relationshipValue;
        return _compare(v, t.op, t.value?.toDouble() ?? 0);
      case 'fact':
        final facts = state['facts'] as List? ?? <String>[];
        final f = t.key ?? '';
        if (t.op == '==' || t.op == null) {
          return facts.any((e) => e.toLowerCase() == f.toLowerCase());
        }
        return false;
      case 'flag':
        final flags = state['flags'] as Map? ?? {};
        final k = t.key ?? '';
        final v = flags[k];
        if (t.op == '==' || t.op == null) return v == t.value;
        if (v is! num) return false;
        return _compare(v.toDouble(), t.op, (t.value as num?)?.toDouble() ?? 0);
      case 'turns':
        final turns = state['_turns'] as int? ?? 0;
        return _compare(turns.toDouble(), t.op, (t.value as num?)?.toDouble() ?? 0);
      default:
        return false;
    }
  }

  bool _compare(double a, String? op, double b) {
    switch (op) {
      case '<':
        return a < b;
      case '>':
        return a > b;
      case '<=':
        return a <= b;
      case '>=':
        return a >= b;
      case '==':
        return (a - b).abs() < 0.001;
      case '!=':
        return (a - b).abs() >= 0.001;
      default:
        return false;
    }
  }

  StoryMessage _withSuggestions(StoryMessage msg, TurnAnalysis analysis) {
    final suggestions = analysis.suggestedActions
        .take(settings.maxSuggestions)
        .toList();
    return StoryMessage(
      id: msg.id,
      storyId: msg.storyId,
      seq: msg.seq,
      role: msg.role,
      kind: msg.kind,
      content: msg.content,
      variants: msg.variants,
      suggestions: suggestions,
    );
  }

  Future<void> _maybeSummarize(Story story) async {
    final every = settings.summarizeEveryTurns < 4 ? 4 : settings.summarizeEveryTurns;
    final since = await mem.turnsSinceLastSummary(story.id, story.lastMessageSeq);
    if (since < every * 2) return;

    final lastSeq = await _db.lastSummarySeq(story.id) ?? 0;
    final rows = await _db.messagesAfterSeq(story.id, lastSeq);
    final recent = mem.transcriptForSummary(rows);
    if (recent.trim().isEmpty) return;
    final oldSummary = mem.currentSummary(await _db.memoriesForStory(story.id));
    final clipped = recent.length > 6000 ? recent.substring(recent.length - 6000) : recent;
    try {
      final summary = await gemini.summarizeStory(oldSummary, clipped);
      await mem.saveSummary(story.id, story.lastMessageSeq, summary);
    } catch (e) {
      debugPrint('Summary skipped for story ${story.id} this cycle: $e');
    }
  }

  /// Pin analysis-reported facts to the relevant NPC so they resurface
  /// in future `buildNpcs` calls.
  Future<void> _pinNpcMemories(
      Story story, TurnAnalysis analysis) async {
    for (final u in analysis.npcUpdates) {
      if (u.name.trim().isEmpty) continue;
      if (u.emotionalState != null && u.emotionalState!.isNotEmpty) {
        await mem.pinNpcMemory(story.id, u.name,
            'mood: ${u.emotionalState}', 0.5, story.lastMessageSeq);
      }
      if (u.location != null && u.location!.isNotEmpty) {
        await mem.pinNpcMemory(story.id, u.name,
            'location: ${u.location}', 0.4, story.lastMessageSeq);
      }
    }
    for (final ev in analysis.events) {
      if (ev.text.trim().isEmpty || ev.kind == 'relationship' ||
          StoryMessage.isRelationshipNoticeText(ev.text)) continue;
      // Pin event to any NPC named in the text.
      for (final n in await _db.npcsForStory(story.id)) {
        if (ev.text.toLowerCase().contains(n.name.toLowerCase())) {
          await mem.pinNpcMemory(
              story.id, n.name, '${ev.kind}: ${ev.text}', 0.5,
              story.lastMessageSeq);
        }
      }
    }
  }

}
