import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/domain/player_action.dart';
import 'package:storyyou/v2/domain/roleplay_input.dart';

void main() {
  test('mixed speech and private narration retain their order', () {
    const text = '*I look away.* Are you okay? *I wonder why.*';
    final segments = parseRoleplay(text);
    expect(segments.map((s) => s.channel), [
      RoleplayChannel.narrated, RoleplayChannel.speech, RoleplayChannel.narrated,
    ]);
    expect(segments[1].text, 'Are you okay?');
    final action = PlayerAction.roleplay(text, targetActorId: 'npc:ari');
    expect(action.kind, PlayerActionKind.act);
    expect(action.targetActorId, 'npc:ari');
    expect(action.spokenText, 'Are you okay?');
    expect(action.text, text);
    expect(PlayerAction.fromJson(action.toJson()).toJson(), action.toJson());
  });

  test('private narration is never addressed to the selected listener', () {
    final action = PlayerAction.roleplay('*I wonder why.*', targetActorId: 'npc:ari');
    expect(action.targetActorId, isNull);
    expect(action.hasSpeech, isFalse);
  });

  test('ordinary speech can retain an explicit listener', () {
    final action = PlayerAction.roleplay('Hello.', targetActorId: 'npc:ari');
    expect(action.kind, PlayerActionKind.say);
    expect(action.targetActorId, 'npc:ari');
    expect(PlayerAction.fromJson(action.toJson()).toJson(), action.toJson());
  });

  test('unclosed narration fails instead of accidentally becoming speech', () {
    expect(() => PlayerAction.roleplay('Hello *I think'), throwsFormatException);
    expect(() => PlayerAction.roleplay('**'), throwsFormatException);
    expect(parseRoleplay(r'Use \* literally').single.text, 'Use * literally');
  });

  test('author-directed scene cues never become protagonist speech', () {
    const cue = '*she starts speaking bout the demon lord attacking the world and thus they summoned heroes which is apparently us and then told us to say status to see our stats*';
    final action = PlayerAction.roleplay(cue);
    expect(action.hasSpeech, isFalse);
    expect(action.spokenText, isEmpty);
    expect(action.targetActorId, isNull);
    expect(roleplayMeaning(parseRoleplay(cue).single), RoleplayMeaning.sceneDirection);
    expect(PlayerAction.fromJson(action.toJson()).text, cue);
    final mixed = parseRoleplay('*Aurelia explains the ritual.* What now? *I wonder if she is lying.* *I step back.*');
    expect(mixed.map((part) => roleplayMeaning(part, actorNames: ['Aurelia von Aster'])),
      [RoleplayMeaning.sceneDirection, RoleplayMeaning.speech,
       RoleplayMeaning.privateThought, RoleplayMeaning.playerAction]);
    expect(roleplayMeaning(parseRoleplay('*look around*').single), RoleplayMeaning.nonSpoken);
    expect(roleplayMeaning(parseRoleplay('*OOC: shift the plot toward the frontier*').single),
      RoleplayMeaning.sceneDirection);
  });

  test('legacy action envelopes retain their original shape', () {
    final action = PlayerAction.act('Inspect the room.');
    expect(action.toJson().containsKey('roleplay'), isFalse);
    expect(PlayerAction.fromJson(action.toJson()).toJson(), action.toJson());
  });
}
