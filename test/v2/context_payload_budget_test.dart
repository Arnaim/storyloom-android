import 'package:flutter_test/flutter_test.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/application/context_payload_budget.dart';
import 'package:storyyou/v2/domain/json_value.dart';

void main() {
  final system = AiMessage(AiRole.system, 'Narrate in the chosen language.');
  int exact(Map<String, Object?> data) =>
      estimateAiMessageTokens(system.utf8Bytes) +
      estimateAiMessageTokens(aiUtf8Length(canonicalJson(data)));

  test('incremental fragments exactly match canonical JSON and full UTF-8 estimates', () {
    final required = <String, Object?>{
      'z': 'বাংলা 🧭',
      'a': {'nested': ['日本語', 'quote " and newline\n', true, null, 1.65]},
      'player': 'Ari',
    };
    final budget = ContextPayloadBudget(system: system,
      inputTokenBudget: 8000, requiredFields: required);
    expect(budget.canonicalPayload, canonicalJson(required));
    expect(budget.estimatedInputTokens, exact(required));
    final rows = <Object?>[{'id': 'one', 'text': 'a'}];
    expect(budget.trySet('longTermMemory', rows), isTrue);
    final expected = {...required, 'longTermMemory': rows};
    expect(budget.estimatedInputTokens, exact(expected));
    final saved = budget.canonicalPayload;
    rows.add({'id': 'two', 'text': '界' * 100});
    expect(budget.trySet('longTermMemory', rows, ceiling: exact(required)), isFalse);
    expect(budget.canonicalPayload, saved);
    expect(budget.trySet('longTermMemory', rows), isTrue);
    expect(budget.canonicalPayload, canonicalJson(expected));
    expect(budget.estimatedInputTokens, exact(expected));
    expect(budget.trySet('a', 'short'), isTrue);
    expected['a'] = 'short';
    expect(budget.canonicalPayload, canonicalJson(expected));
    expect(budget.estimatedInputTokens, exact(expected));
  });

  test('narration puts the latest intent last without changing the token count', () {
    final data = <String, Object?>{
      'action': {'text': 'Where are we?'},
      'roleplaySegments': [{'channel': 'speech', 'text': 'Where are we?'}],
      'recentTurns': [{'action': 'Earlier question'}],
      'cast': ['Ari'],
    };
    final budget = ContextPayloadBudget(system: system,
      inputTokenBudget: 8000, requiredFields: data);
    final prompt = budget.narrationPayload;
    expect(aiUtf8Length(prompt), aiUtf8Length(budget.canonicalPayload));
    expect(prompt.indexOf('"cast"'), lessThan(prompt.indexOf('"recentTurns"')));
    expect(prompt.indexOf('"recentTurns"'), lessThan(prompt.indexOf('"action":{')));
    expect(prompt.indexOf('"roleplaySegments"'), greaterThan(prompt.indexOf('"action":{')));
    expect(budget.estimatedInputTokens, exact(data));
  });

  test('mandatory context is rejected when undersized; optional rejection is atomic', () {
    final data = <String, Object?>{'a': 'complete action', 'b': 'পাঠ'};
    final limit = exact(data);
    final budget = ContextPayloadBudget(system: system,
      inputTokenBudget: limit, requiredFields: data);
    expect(budget.trySet('large', 'large optional field'), isFalse);
    expect(budget.canonicalPayload, canonicalJson(data));
    expect(() => ContextPayloadBudget(system: system,
      inputTokenBudget: limit - 1, requiredFields: data),
      throwsA(isA<AiFailure>().having((failure) => failure.kind, 'kind', AiFailureKind.budget)));
  });

  test('hard message byte ceiling applies even with a very large token budget', () {
    final budget = ContextPayloadBudget(system: system,
      inputTokenBudget: 1000000, requiredFields: const {'action': 'wait'});
    final initial = budget.canonicalPayload;
    expect(budget.trySet('oversized', 'x' * AiLimits.maxMessageBytes), isFalse);
    expect(budget.canonicalPayload, initial);
  });
}
