import 'json_value.dart';
import 'narrative_models.dart';
import 'rpg_models.dart';
import 'social_models.dart';

enum PlayerActionKind { opening, say, act, continueStory, wait, move, rpg, think, ooc, mixed }

/// Explicit player intent. Free-form prose remains prose: the model cannot
/// silently turn dialogue into a different player command.
final class PlayerAction {
  PlayerAction._(this.kind, this.text, this.minutes, this.destinationId, {this.targetActorId, this.socialGesture, this.arcId, this.arcChoice, this.rpgCommand});

  final PlayerActionKind kind;
  final String text;
  final int? minutes;
  final String? destinationId;
  final String? targetActorId;
  final SocialGesture? socialGesture;
  final String? arcId;
  final ArcChoice? arcChoice;
  final RpgCommand? rpgCommand;

  factory PlayerAction.opening() =>
      PlayerAction._(PlayerActionKind.opening, 'Begin story', null, null);
  factory PlayerAction.say(String text) =>
      PlayerAction._(PlayerActionKind.say, _text(text), null, null);
  /// Explicit directed dialogue. A mentioned name in prose is not evidence
  /// that the named actor heard the utterance.
  factory PlayerAction.sayTo(String actorId, String text) {
    final id = requireText(actorId, 'target actor');
    if (id == 'player' || id.length > 512) {
      throw const FormatException('Invalid dialogue target');
    }
    return PlayerAction._(PlayerActionKind.say, _text(text), null, null, targetActorId: id);
  }

  factory PlayerAction.socialTo(String actorId, SocialGesture gesture) {
    final directed = PlayerAction.sayTo(actorId, gestureText(gesture));
    return PlayerAction._(PlayerActionKind.say, directed.text, null, null,
      targetActorId: directed.targetActorId, socialGesture: gesture);
  }

  /// An out-of-story preference, not an in-world movement or dialogue.
  factory PlayerAction.chooseArc(String arcId, ArcChoice choice) {
    final id = requireText(arcId, 'arc ID');
    if (id.length > 128) throw const FormatException('Invalid arc ID');
    return PlayerAction._(PlayerActionKind.act, arcChoiceText(choice), null, null,
      arcId: id, arcChoice: choice);
  }

  factory PlayerAction.act(String text) =>
      PlayerAction._(PlayerActionKind.act, _text(text), null, null);
  factory PlayerAction.think(String text) =>
      PlayerAction._(PlayerActionKind.think, _text(text), null, null);
  factory PlayerAction.ooc(String text) =>
      PlayerAction._(PlayerActionKind.ooc, _text(text), null, null);

  /// Mixed mode is opt-in: only explicit quoted spans are audible.
  /// Asterisks delimit physical actions; unmarked text is rejected.
  factory PlayerAction.mixed(String text, {String? targetActorId}) {
    final value = _text(text);
    _mixedSpeech(value);
    final target = targetActorId == null ? null
        : PlayerAction.sayTo(targetActorId, 'speech').targetActorId;
    return PlayerAction._(PlayerActionKind.mixed, value, null, null,
      targetActorId: target);
  }

  bool get isPrivateInput =>
      kind == PlayerActionKind.think || kind == PlayerActionKind.ooc;
  bool get hasSpeech =>
      kind == PlayerActionKind.say || kind == PlayerActionKind.mixed;
  String? get spokenText => switch (kind) {
    PlayerActionKind.say => text,
    PlayerActionKind.mixed => _mixedSpeech(text),
    _ => null,
  };

  static String _mixedSpeech(String value) {
    final pattern = RegExp(r'(?:"([^"\n]+)"|“([^”\n]+)”|\*([^*\n]+)\*)');
    final speech = <String>[];
    var hasAction = false;
    var end = 0;
    for (final match in pattern.allMatches(value)) {
      if (value.substring(end, match.start).trim().isNotEmpty) {
        throw const FormatException('Use quotes for speech and asterisks for actions');
      }
      final said = match.group(1) ?? match.group(2);
      final body = (said ?? match.group(3)!).trim();
      if (body.isEmpty) throw const FormatException('Empty mixed input segment');
      if (said != null) {
        speech.add(body);
      } else {
        hasAction = true;
      }
      end = match.end;
    }
    if (value.substring(end).trim().isNotEmpty || !hasAction || speech.isEmpty) {
      throw const FormatException('Mixed input needs both *action* and "speech"');
    }
    return speech.join('\n');
  }

  factory PlayerAction.continueStory() =>
      PlayerAction._(PlayerActionKind.continueStory, 'Continue story', null, null);

  factory PlayerAction.wait(int minutes) {
    if (minutes < 1 || minutes > 1440) {
      throw const FormatException('Wait must be between 1 and 1440 minutes');
    }
    return PlayerAction._(PlayerActionKind.wait, 'Wait $minutes minutes', minutes, null);
  }

  factory PlayerAction.move(String destinationId) {
    final id = requireText(destinationId, 'destination ID');
    if (id.length > 512) throw const FormatException('Destination ID too long');
    return PlayerAction._(PlayerActionKind.move, 'Travel to $id', null, id);
  }

  /// Mechanical intent references immutable authored rules. It cannot carry
  /// a caller-supplied roll, difficulty, cost, reward or outcome.
  factory PlayerAction.rpg(RpgCommand command) => PlayerAction._(
    PlayerActionKind.rpg, command.text, null, null, rpgCommand: command);

  factory PlayerAction.check(String checkId, {String? assistantId}) =>
      PlayerAction.rpg(RpgCommand.check(checkId, assistantId: assistantId));
  factory PlayerAction.useItem(String itemId) => PlayerAction.rpg(RpgCommand.useItem(itemId));
  factory PlayerAction.craft(String recipeId) => PlayerAction.rpg(RpgCommand.craft(recipeId));
  factory PlayerAction.equip(String itemId) => PlayerAction.rpg(RpgCommand.equip(itemId));
  factory PlayerAction.unequip(String itemId) => PlayerAction.rpg(RpgCommand.unequip(itemId));
  factory PlayerAction.recruit(String actorId) => PlayerAction.rpg(RpgCommand.recruit(actorId));
  factory PlayerAction.dismiss(String actorId) => PlayerAction.rpg(RpgCommand.dismiss(actorId));

  static String _text(String text) {
    final value = requireText(text.trim(), 'player action');
    if (value.length > 8000) throw const FormatException('Player action too long');
    return value;
  }

  Map<String, Object?> toJson() => {
    'kind': kind.name, 'text': text,
    if (minutes != null) 'minutes': minutes,
    if (destinationId != null) 'destinationId': destinationId,
    if (targetActorId != null) 'targetActorId': targetActorId,
    if (socialGesture != null) 'socialGesture': socialGesture!.name,
    'arcId': ?arcId,
    if (arcChoice != null) 'arcChoice': arcChoice!.name,
    if (rpgCommand != null) 'rpgCommand': rpgCommand!.toJson(),
  };

  factory PlayerAction.fromJson(Object? value) {
    final data = jsonObject(value);
    final kind = PlayerActionKind.values.byName(requireText(data['kind'], 'action kind'));
    final action = switch (kind) {
      PlayerActionKind.opening => PlayerAction.opening(),
      PlayerActionKind.say => data['socialGesture'] != null
          ? PlayerAction.socialTo(requireText(data['targetActorId'], 'target actor'),
              SocialGesture.values.byName(requireText(data['socialGesture'], 'gesture')))
          : data['targetActorId'] == null
          ? PlayerAction.say(requireText(data['text'], 'speech'))
          : PlayerAction.sayTo(requireText(data['targetActorId'], 'target actor'),
              requireText(data['text'], 'speech')),
      PlayerActionKind.act => data['arcChoice'] == null
          ? PlayerAction.act(requireText(data['text'], 'action'))
          : PlayerAction.chooseArc(requireText(data['arcId'], 'arc ID'),
              ArcChoice.values.byName(requireText(data['arcChoice'], 'arc choice'))),
      PlayerActionKind.think => PlayerAction.think(requireText(data['text'], 'thought')),
      PlayerActionKind.ooc => PlayerAction.ooc(requireText(data['text'], 'OOC instruction')),
      PlayerActionKind.mixed => PlayerAction.mixed(
          requireText(data['text'], 'mixed input'),
          targetActorId: data['targetActorId'] == null ? null
              : requireText(data['targetActorId'], 'target actor')),
      PlayerActionKind.continueStory => PlayerAction.continueStory(),
      PlayerActionKind.wait => PlayerAction.wait(requireInt(data['minutes'], 'minutes', min: 1)),
      PlayerActionKind.move => PlayerAction.move(requireText(data['destinationId'], 'destination')),
      PlayerActionKind.rpg => PlayerAction.rpg(RpgCommand.fromJson(data['rpgCommand'])),
    };
    if (canonicalJson(action.toJson()) != canonicalJson(data)) {
      throw const FormatException('Invalid action envelope');
    }
    return action;
  }
}
