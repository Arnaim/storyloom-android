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
      npcContext: buildNpcs(npcs),
      state: story.currentState,
    );
    final systemPrompt = buildSystemPrompt(scenario, useKaomoji: settings.useKaomoji);
    // This supplied opening is authored text, not a request for an AI rewrite.
    // Keep the original analysis, persistence, restart and all later turns.
    final opening = scenario.title == 'Arcanum Academy' && scenario.seedVersion == 4
        ? scenario.openingScene
        : (await gemini.generateOpening(prompt, systemPrompt: systemPrompt)).trim();

    final seq = story.lastMessageSeq + 1;
    await _db.updateStory(story.copyWith(lastMessageSeq: seq));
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

    final analysis = await _safeAnalyze(story, opening);
    if (analysis != null) {
      await applyAnalysisToWorld(story, analysis);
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
    await _db.updateStory(refreshed!.copyWith(
      lastMessageSeq: nextSeq,
      turnCount: refreshed.turnCount + 1,
      status: 'active',
    ));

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
      final analysis = await _safeAnalyze(refreshed, narrative);
      if (analysis != null) {
        analysisOk = true;
        finalMsg = _withSuggestions(finalMsg, analysis);
        await _db.updateMessageField(finalMsg.id, suggest: finalMsg.suggestions);
        systemMsgs = await applyAnalysisToWorld(refreshed, analysis);
        await _maybeSummarize(refreshed);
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

  Future<TurnResult> regenerate(
    int storyId, {
    void Function(String delta)? onChunk,
  }) async {
    final story = await _db.getStory(storyId);
    if (story == null) throw StateError('Story $storyId not found');
    final scenario = await _resolveScenario(story);
    if (scenario == null) throw StateError('Scenario missing for story $storyId');

    final msgs = await _db.messagesForStory(storyId);
    StoryMessage? target;
    for (final m in msgs.reversed) {
      if (!m.isUser && m.kind == 'narration') {
        target = m;
        break;
      }
    }
    if (target == null) {
      throw const AiException('There is nothing to regenerate yet.', retryable: false);
    }

    await _db.deleteMessageById(target.id);
    final rewound = story.copyWith(lastMessageSeq: target.seq - 1, status: 'active');
    await _db.updateStory(rewound);

    final bundle = await _buildBundle(scenario, rewound, isContinue: false);
    final buffer = StringBuffer();
    await for (final part in gemini.generateNarrative(bundle)) {
      buffer.write(part);
      onChunk?.call(part);
    }
    final narrative = buffer.toString().trim();

    final nextSeq = rewound.lastMessageSeq + 1;
    final assistantId = await _db.insertMessage(StoryMessage(
      storyId: storyId,
      seq: nextSeq,
      role: 'assistant',
      kind: 'narration',
      content: narrative,
      variants: [narrative],
    ));
    final updated = await _db.getStory(storyId);
    await _db.updateStory(updated!.copyWith(
      lastMessageSeq: nextSeq,
      status: 'active',
    ));

    var finalMsg = StoryMessage(
      id: assistantId,
      storyId: storyId,
      seq: nextSeq,
      role: 'assistant',
      kind: 'narration',
      content: narrative,
      variants: [narrative],
    );
    var analysisOk = false;
    List<StoryMessage> systemMsgs = const [];
    if (settings.autoMemory) {
      final analysis = await _safeAnalyze(updated, narrative);
      if (analysis != null) {
        analysisOk = true;
        finalMsg = _withSuggestions(finalMsg, analysis);
        await _db.updateMessageField(finalMsg.id, suggest: finalMsg.suggestions);
        systemMsgs = await applyAnalysisToWorld(updated, analysis);
        await _maybeSummarize(updated);
      }
    }
    await _db.touchPlayed(storyId);
    await _saveWorldSnapshot(storyId, nextSeq);
    return TurnResult(
      userMessage: null,
      assistantMessage: finalMsg,
      systemMessages: systemMsgs,
      analysisOk: analysisOk,
    );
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

    // Generate new opening
    return generateOpening(storyId);
  }

  /// Inserts the scenario's NPC templates as the story's starting cast.
  Future<void> _seedScenarioCast(int storyId, Scenario scenario) async {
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
      await _db.upsertNpc(StoryNPC(
        storyId: storyId,
        name: name.length > 120 ? name.substring(0, 120) : name,
        details: details,
        relationshipValue: (tpl['relationship'] as num?)?.toDouble() ?? 0,
      ));
    }
  }

  /// Rewind to a specific sequence number and continue from there with an
  /// action. Restores the world exactly as it was right after the message at
  /// [targetSeq] (per-turn snapshots), deletes everything after it, then runs
  /// the new action as a proper player turn.
  Future<TurnResult> rewindTo(
    int storyId,
    int targetSeq,
    String actionText, {
    bool isAction = false,
    void Function(String delta)? onChunk,
  }) async {
    final story = await _db.getStory(storyId);
    if (story == null) throw StateError('Story $storyId not found');
    final scenario = await _resolveScenario(story);
    if (scenario == null) throw StateError('Scenario missing for story $storyId');

    final snap = await _db.worldSnapshotAt(storyId, targetSeq);
    if (snap == null) {
      throw const AiException(
          'No saved checkpoint exists that far back (rewind checkpoints start '
          'with this app update). Use Restart instead.',
          retryable: false);
    }

    // Drop the abandoned timeline: messages and snapshots after the target.
    await _db.deleteMessagesAfterSeq(storyId, targetSeq);
    await _db.deleteSnapshotsAfterSeq(storyId, targetSeq);

    // Restore world state + NPCs/quests/items from the checkpoint.
    final restoredState = Map<String, dynamic>.from(snap['state'] as Map? ?? const {});
    await _db.restoreWorldData(storyId, snap);

    final narrations = await _db.countNarrationsUpTo(storyId, targetSeq);
    final rewound = story.copyWith(
      lastMessageSeq: targetSeq,
      turnCount: narrations,
      currentState: restoredState,
      status: 'active',
    );
    await _db.updateStory(rewound);

    // With a new action: persist it so the transcript stays complete.
    // Without one: this is a pure "return to this point" rewind.
    final actionFlag = isAction || StoryMessage.isActionSyntax(actionText);
    final cleanAction = StoryMessage.stripActionSyntax(actionText);
    final hasAction = cleanAction.isNotEmpty;
    StoryMessage? userMsg;
    var seqAfterTarget = targetSeq;
    if (hasAction) {
      seqAfterTarget = targetSeq + 1;
      userMsg = StoryMessage(
        storyId: storyId,
        seq: seqAfterTarget,
        role: 'user',
        kind: actionFlag ? 'action' : 'speech',
        content: cleanAction,
      );
      await _db.updateStory(rewound.copyWith(lastMessageSeq: seqAfterTarget));
      await _db.insertMessage(userMsg);
    }

    final bundle = await _buildBundle(
      scenario,
      rewound.copyWith(lastMessageSeq: seqAfterTarget),
      actionText: hasAction ? cleanAction : null,
      isContinue: !hasAction,
      isAction: actionFlag,
    );
    final buffer = StringBuffer();
    await for (final part in gemini.generateNarrative(bundle)) {
      buffer.write(part);
      onChunk?.call(part);
    }
    final narrative = buffer.toString().trim();

    final nextSeq = seqAfterTarget + 1;
    final assistantId = await _db.insertMessage(StoryMessage(
      storyId: storyId,
      seq: nextSeq,
      role: 'assistant',
      kind: 'narration',
      content: narrative,
      variants: [narrative],
    ));
    final refreshed = await _db.getStory(storyId);
    await _db.updateStory(refreshed!.copyWith(
      lastMessageSeq: nextSeq,
      turnCount: refreshed.turnCount + 1,
      status: 'active',
    ));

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
      final analysis = await _safeAnalyze(refreshed, narrative);
      if (analysis != null) {
        analysisOk = true;
        finalMsg = _withSuggestions(finalMsg, analysis);
        await _db.updateMessageField(finalMsg.id, suggest: finalMsg.suggestions);
        systemMsgs = await applyAnalysisToWorld(refreshed, analysis);
        await _maybeSummarize(refreshed);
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

  /// Captures the complete world (state map + NPCs + quests + items) after the
  /// turn ending at [seq], so rewinds can restore it exactly.
  Future<void> _saveWorldSnapshot(int storyId, int seq) async {
    try {
      final story = await _db.getStory(storyId);
      if (story == null) return;
      final npcs = await _db.npcsForStory(storyId);
      final quests = await _db.questsForStory(storyId);
      final items = await _db.inventoryForStory(storyId);
      await _db.saveWorldSnapshot(storyId, seq, {
        'state': story.currentState,
        'npcs': npcs.map((n) => n.toJson()).toList(),
        'quests': quests.map((q) => q.toJson()).toList(),
        'items': items.map((i) => i.toJson()).toList(),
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
      final scene = buildScene(recent);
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
    for (final u in analysis.npcUpdates) {
      var npc = _db.findNpc(npcs, u.name);
      if (u.name.trim().isEmpty) continue;
      if (npc == null) {
        npc = StoryNPC(storyId: story.id,
            name: u.name.length > 120 ? u.name.substring(0, 120) : u.name);
        npcs.add(npc);
      }
      npc = StoryNPC(
        id: npc.id,
        storyId: npc.storyId,
        name: npc.name,
        details: npc.details,
        relationshipValue: u.relationshipDelta != 0
            ? ((npc.relationshipValue + u.relationshipDelta).clamp(-100.0, 100.0))
            : npc.relationshipValue,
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
      if (u.relationshipDelta != 0) {
        notes.add((
          'relationship',
          "${npc.name}'s trust ${u.relationshipDelta > 0 ? 'increased' : 'decreased'}."
        ));
      }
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
      if (ev.text.trim().isEmpty) continue;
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

    // Relationship drift — unmentioned NPCs cool off over time.
    await _applyRelationshipDrift(story, analysis);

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

  /// Relationship drift — NPCs not mentioned in this turn's analysis
  /// cool off slightly. Keeps cast from freezing at their initial values.
  Future<void> _applyRelationshipDrift(
      Story story, TurnAnalysis analysis) async {
    final mentioned = analysis.npcUpdates.map((u) => u.name.toLowerCase()).toSet();
    final npcs = await _db.npcsForStory(story.id);
    for (final npc in npcs) {
      if (mentioned.contains(npc.name.toLowerCase())) continue;
      final newRel = (npc.relationshipValue - 0.5).clamp(-100.0, 100.0);
      final newState = _emotionalStateFor(newRel);
      await _db.upsertNpc(StoryNPC(
        id: npc.id,
        storyId: npc.storyId,
        name: npc.name,
        details: npc.details,
        relationshipValue: newRel,
        emotionalState: npc.emotionalState.isEmpty ? newState : npc.emotionalState,
        status: npc.status,
        location: npc.location,
      ));
    }
  }

  /// Pin analysis-reported facts to the relevant NPC so they resurface
  /// in future `buildNpcs` calls.
  Future<void> _pinNpcMemories(
      Story story, TurnAnalysis analysis) async {
    for (final u in analysis.npcUpdates) {
      if (u.name.trim().isEmpty) continue;
      if (u.relationshipDelta != 0) {
        final direction =
            u.relationshipDelta > 0 ? 'trust increased' : 'trust decreased';
        await mem.pinNpcMemory(
            story.id, u.name,
            '$direction by ${u.relationshipDelta.round()}.', 0.6,
            story.lastMessageSeq);
      }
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
      if (ev.text.trim().isEmpty) continue;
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

  /// Map a relationship value to a default emotional state label.
  static String _emotionalStateFor(double rel) {
    if (rel >= 60) return 'devoted';
    if (rel >= 25) return 'friendly';
    if (rel > -25) return 'neutral';
    if (rel > -60) return 'wary';
    return 'hostile';
  }
}