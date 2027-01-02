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

  test('legacy action envelopes retain their original shape', () {
    final action = PlayerAction.act('Inspect the room.');
    expect(action.toJson().containsKey('roleplay'), isFalse);
    expect(PlayerAction.fromJson(action.toJson()).toJson(), action.toJson());
  });
}
