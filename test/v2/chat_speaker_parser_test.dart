import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/presentation/chat_speaker_parser.dart';
import 'package:storyyou/v2/domain/world_event.dart';
import 'package:storyyou/v2/domain/world_state.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';

import 'presentation_test_support.dart';

void main() {
  const cast = {'npc:a': 'Ari', 'npc:b': 'Bo', 'player': 'Mina'};
  test('explicit unique speaker labels split multiple speakers and retain narration', () {
    final segments = parseChatSpeakers('Ari: "Hello."\n\nShe waves.\n**Bo:** “Hi!”', cast);
    expect(segments.map((s) => s.actorId), ['npc:a', null, 'npc:b']);
    expect(segments.map((s) => s.text), ['"Hello."', 'She waves.', '“Hi!”']);
  });
  test('ambiguous names, unknown speakers and unlabelled prose never get a portrait', () {
    const prose = 'Ari smiled. "Hello."\nMina: "Hi."\nUnknown: "Bye."';
    final result = parseChatSpeakers(prose, cast);
    expect(result.single.actorId, isNull);
    expect(result.single.text, prose);
    expect(parseChatSpeakers('Ari: "Hello."', {...cast, 'npc:c': 'Ari'}).single.actorId, isNull);
    expect(parseChatSpeakers('Ari: "unfinished', cast).single.actorId, isNull);
  });
  test('unique short names and authored nicknames resolve without guessing', () {
    const names = {'npc:a': 'Lyra Vey', 'npc:b': 'Brynn Oakward',
      'npc:c': 'Juniper "June" Cross'};
    final result = parseChatSpeakers('Lyra: "Hello."\nBrynn: “Breakfast?”\nJune: "Ready."', names);
    expect(result.map((s) => s.actorId), ['npc:a', 'npc:b', 'npc:c']);
    expect(parseChatSpeakers('Lyra: "Hello."', {...names, 'npc:d': 'Lyra Stone'})
      .single.actorId, isNull);
    expect(parseChatSpeakers('Lyra smiles. "Hello."', names).single.actorId, isNull);
  });

  test('explicit speaker supports plain dialogue and inline actions', () {
    final result = parseChatSpeakers('Ari: Hello!\nBo: *She waves.* "Hi!"', cast);
    expect(result.map((s) => s.actorId), ['npc:a', 'npc:b']);
    expect(result.last.text, '*She waves.* "Hi!"');
    expect(parseChatSpeakers('Ari: *She waves.*', cast).single.actorId, isNull);
  });

  test('speaker presence uses checkpoint locations, not the player listener', () {
    final initial = WorldState.initial(presentationScenario(),
      mode: ExperienceMode.story, playerName: 'Mina', randomSeed: 2);
    final local = reduceWorld(initial, [
      WorldEvent.moveActor('player', 'hall'),
      WorldEvent.moveActor('guide', 'hall'),
    ]);
    expect(isConfirmedChatSpeaker('guide', local), isTrue);
    final remote = reduceWorld(local, [WorldEvent.moveActor('guide', 'garden')]);
    expect(isConfirmedChatSpeaker('guide', remote), isFalse);
    expect(isConfirmedChatSpeaker('player', local), isFalse);
    expect(isConfirmedChatSpeaker('unknown', local), isFalse);
  });
}
