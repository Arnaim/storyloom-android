import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storyyou/v2/application/ai_gateway.dart';
import 'package:storyyou/v2/domain/json_value.dart';
import 'package:storyyou/v2/domain/scenario_definition.dart';
import 'package:storyyou/v2/infrastructure/session_preferences_store.dart';
import 'package:storyyou/v2/presentation/storyyou_session.dart';

import 'presentation_test_support.dart';

void main() {
  test('reading appearance is optional, bounded and independent of AI settings', () {
    final old = SessionPreferences(inputTokenBudget: 12000).toJson();
    final defaults = SessionPreferences.fromJson(old);
    expect(defaults.readerFontSize, 18);
    expect(defaults.readerLineSpacing, 1.65);
    expect(defaults.showSceneArt, isTrue);
    expect(defaults.focusReading, isFalse);
    expect(defaults.toJson(), old);
    final changed = defaults.copyWith(
      readerFontSize: 26, readerLineSpacing: 1.9, showSceneArt: false, focusReading: true,
    );
    final decoded = SessionPreferences.fromJson(changed.toJson());
    expect(decoded.readerFontSize, 26);
    expect(decoded.readerLineSpacing, 1.9);
    expect(decoded.showSceneArt, isFalse);
    expect(decoded.focusReading, isTrue);
    expect(decoded.copyWith(darkMode: false).focusReading, isTrue);
    expect(decoded.inputTokenBudget, 12000);
    expect(decoded.copyWith(temperature: 0.3).readerFontSize, 26);
    expect(decoded.copyWith(readerFontSize: 18, readerLineSpacing: 1.65,
      showSceneArt: true, focusReading: false).toJson(), old);
    for (final invalid in [
      {'readerFontSize': 500}, {'readerFontSize': '18'}, {'readerFontSize': null},
      {'readerLineSpacing': 0.1}, {'readerLineSpacing': '1.65'},
      {'showSceneArt': 1}, {'showSceneArt': null},
      {'focusReading': 1}, {'focusReading': null},
    ]) {
      expect(() => SessionPreferences.fromJson({...old, ...invalid}), throwsFormatException);
    }
  });

  test('scene background, portraits and bubble opacity are independent and durable', () {
    final old = SessionPreferences().toJson();
    final defaults = SessionPreferences.fromJson(old);
    expect(defaults.showCharacterPortraits, isTrue);
    expect(defaults.chatBubbleOpacity, 0.85);
    final changed = defaults.copyWith(showSceneArt: false, chatBubbleOpacity: 0.7);
    final restored = SessionPreferences.fromJson(changed.toJson());
    expect(restored.showSceneArt, isFalse);
    expect(restored.showCharacterPortraits, isTrue);
    expect(restored.chatBubbleOpacity, 0.7);
    expect(restored.copyWith(showCharacterPortraits: false).showSceneArt, isFalse);
    expect(() => SessionPreferences.fromJson({...old, 'chatBubbleOpacity': 0.4}),
        throwsFormatException);
    expect(() => SessionPreferences.fromJson({...old, 'showCharacterPortraits': 1}),
        throwsFormatException);
  });

  test('response style persists without changing provider output caps', () {
    final old = SessionPreferences(maxOutputTokens: 2048).toJson();
    expect(old.containsKey('responseStyle'), isFalse);
    final defaults = SessionPreferences.fromJson(old);
    expect(defaults.responseStyle, ResponseStyle.balanced);
    for (final style in ResponseStyle.values) {
      final saved = defaults.copyWith(responseStyle: style);
      final restored = SessionPreferences.fromJson(saved.toJson());
      expect(restored.responseStyle, style);
      expect(restored.maxOutputTokens, 2048);
    }
    expect(() => SessionPreferences.fromJson({...old, 'responseStyle': 'bad'}),
        throwsFormatException);
  });

  test('daily app limits preserve M11 preferences and reject invalid caps', () {
    final before = SessionPreferences().toJson()
      ..remove('dailyCallLimit')
      ..remove('dailyTokenLimit');
    final restored = SessionPreferences.fromJson(before);
    expect(restored.dailyCallLimit, 0);
    expect(restored.dailyTokenLimit, 0);
    final limits = restored.copyWith(
      dailyCallLimit: 30,
      dailyTokenLimit: 90000,
    );
    final decoded = SessionPreferences.fromJson(limits.toJson());
    expect(decoded.dailyCallLimit, 30);
    expect(decoded.dailyTokenLimit, 90000);
    expect(() => restored.copyWith(dailyCallLimit: -1), throwsFormatException);
    expect(
      () => restored.copyWith(dailyTokenLimit: 1000000001),
      throwsFormatException,
    );
    expect(
      () => SessionPreferences.fromJson({...before, 'dailyCallLimit': '30'}),
      throwsFormatException,
    );
  });

  test('v2 preferences round trip metadata and never read or overwrite legacy settings', () async {
    SharedPreferences.setMockInitialValues({'settings': 'LEGACY_SENTINEL'});
    final shared = await SharedPreferences.getInstance();
    final store = SharedSessionPreferencesStore(shared);
    expect((await store.load()).profile, isNull);
    final profile = AiProfile(
      id: 'primary-openRouter',
      provider: AiProvider.openRouter,
      model: 'openrouter/free',
      freeOnly: true,
    );
    final preferences = SessionPreferences(
      profile: profile,
      darkMode: false,
      extractObservations: true,
      inputTokenBudget: 12000,
      maxOutputTokens: 2048,
      temperature: 0.5,
    );
    await store.save(preferences);
    expect(
      canonicalJson((await store.load()).toJson()),
      canonicalJson(preferences.toJson()),
    );
    expect(shared.getString('settings'), 'LEGACY_SENTINEL');
    expect(shared.getKeys(), {'settings', SharedSessionPreferencesStore.key});
    expect(jsonEncode(preferences.toJson()), isNot(contains('apiKey')));
    expect(
      () => SessionPreferences.fromJson({
        ...preferences.toJson(),
        'apiKey': 'UNWANTED',
      }),
      throwsFormatException,
    );
    expect(
      () => SessionPreferences(inputTokenBudget: 20),
      throwsFormatException,
    );
    expect(
      () => SessionPreferences(maxOutputTokens: 40000),
      throwsFormatException,
    );
    expect(
      () => SessionPreferences(temperature: double.nan),
      throwsFormatException,
    );
  });

  test(
    'malformed preference metadata is recoverable without overwriting it',
    () async {
      final valid = SessionPreferences(
        profile: AiProfile(
          id: 'profile',
          provider: AiProvider.openRouter,
          model: 'openrouter/free',
          freeOnly: true,
        ),
      ).toJson();
      final profile = valid['profile']! as Map<String, Object?>;
      for (final raw in <Object>[
        42,
        '{INVALID_JSON',
        'x' * (16 * 1024 + 1),
        for (final mutation in <Map<String, Object?>>[
          {'provider': 'unknown-provider'},
          {'supportsJson': 'yes'},
          {'customBaseUrl': 22},
        ])
          jsonEncode({
            ...valid,
            'profile': {...profile, ...mutation},
          }),
      ]) {
        SharedPreferences.setMockInitialValues({
          SharedSessionPreferencesStore.key: raw,
          'settings': 'LEGACY_SENTINEL',
        });
        final shared = await SharedPreferences.getInstance();
        await expectLater(
          SharedSessionPreferencesStore(shared).load(),
          throwsFormatException,
        );
        expect(shared.get(SharedSessionPreferencesStore.key), raw);
        expect(shared.getString('settings'), 'LEGACY_SENTINEL');
      }
    },
  );

  test('session refresh and fresh adventure creation call no provider and pin the reviewed revision', () async {
    final harness = await createPresentationHarness();
    addTearDown(harness.close);
    final original = await harness.session.catalog.getScenario('ui:archive');
    await harness.repo.scenarios.publishScenario(
      definition: presentationScenario(revision: 2, title: 'Revised archive'),
      expectedLatestRevision: 1,
    );
    await harness.session.refresh();
    expect(harness.session.catalogEntries.single.revision, 2);
    final adventure = await harness.session.createAdventure(
      original,
      mode: ExperienceMode.story,
      playerName: '  Reader  ',
    );
    expect(adventure.state.scenarioRevision, 1);
    expect(adventure.revision, 0);
    expect(adventure.state.minute, 0);
    expect(await harness.repo.history(adventure.id), isEmpty);
    await harness.session.refresh();
    expect(harness.gateway.calls, isEmpty);
    expect(harness.gateway.discoveries, isEmpty);
    expect((await harness.repo.head(adventure.id)).state.minute, 0);
    expect(harness.session.adventures.single.id, adventure.id);
    expect(harness.session.newId('turn'), isNot(harness.session.newId('turn')));
  });

  test(
    'failed preference persistence leaves active generation choices unchanged',
    () async {
      final harness = await createPresentationHarness();
      addTearDown(harness.close);
      final before = harness.session.preferences;
      harness.preferencesStore.failSave = true;
      await expectLater(
        harness.session.savePreferences(before.copyWith(darkMode: false)),
        throwsA(isA<AiFailure>()),
      );
      expect(harness.session.preferences, same(before));
      expect(harness.gateway.calls, isEmpty);
      await harness.session.close();
      await harness.session.close();
      await expectLater(
        harness.session.savePreferences(before),
        throwsStateError,
      );
    },
  );

  test(
    'UI error messages never echo raw provider responses or imported contents',
    () {
      expect(
        safeUiError(const FormatException('PRIVATE_FILE_AND_KEY')),
        isNot(contains('PRIVATE_FILE_AND_KEY')),
      );
      expect(
        safeUiError(StateError('PRIVATE_PROVIDER_BODY')),
        isNot(contains('PRIVATE_PROVIDER_BODY')),
      );
      expect(
        safeUiError(const AiFailure(AiFailureKind.rateLimited)),
        contains('quota'),
      );
      expect(
        safeUiError(const AiFailure(AiFailureKind.policy)),
        contains('content rules'),
      );
      expect(
        safeUiError(const AiFailure(AiFailureKind.cancelled)),
        contains('may still count'),
      );
    },
  );
}
