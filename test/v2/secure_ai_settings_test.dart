import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storyloom/v2/application/ai_gateway.dart';
import 'package:storyloom/v2/infrastructure/ai/secure_ai_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final profile = AiProfile(
    id: 'native-options',
    provider: AiProvider.custom,
    model: 'fixture-model',
    customBaseUrl: 'https://example.invalid/v1',
  );
  final scopedKey = 'storyloom.v2.ai.secret.${profile.credentialScope}';

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'Android credential operations disable automatic destructive reset',
    () async {
      final calls = <MethodCall>[];
      final values = <String, String>{'unrelated-key': 'unrelated-fixture'};
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        final args = Map<String, Object?>.from(call.arguments as Map);
        final options = Map<String, Object?>.from(args['options'] as Map);
        expect(options['resetOnError'], 'false');
        expect(args['key'], scopedKey);
        switch (call.method) {
          case 'write':
            values[args['key']! as String] = args['value']! as String;
            return null;
          case 'read':
            return values[args['key']! as String];
          case 'delete':
            values.remove(args['key']);
            return null;
          default:
            fail('Unexpected secure-storage operation');
        }
      });

      final store = SecureAiSecretStore();
      await store.write(profile, 'fixture-only-key');
      expect(await store.read(profile), 'fixture-only-key');
      await store.delete(profile);
      expect(await store.read(profile), isNull);
      expect(calls.map((call) => call.method), [
        'write',
        'read',
        'delete',
        'read',
      ]);
      expect(values, {'unrelated-key': 'unrelated-fixture'});
    },
  );

  for (final operation in ['read', 'write', 'delete']) {
    test(
      'Android $operation failure stays visible without reset or retry',
      () async {
        final calls = <MethodCall>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          final args = Map<String, Object?>.from(call.arguments as Map);
          final options = Map<String, Object?>.from(args['options'] as Map);
          expect(options['resetOnError'], 'false');
          expect(args['key'], scopedKey);
          throw PlatformException(
            code: 'native-storage-unavailable',
            message: 'PRIVATE_PLATFORM_DETAIL',
          );
        });

        final store = SecureAiSecretStore();
        final Future<Object?> result = switch (operation) {
          'read' => store.read(profile),
          'write' => store.write(profile, 'fixture-only-key'),
          _ => store.delete(profile),
        };
        await expectLater(
          result,
          throwsA(
            isA<AiFailure>()
                .having(
                  (failure) => failure.kind,
                  'kind',
                  AiFailureKind.credentialStore,
                )
                .having(
                  (failure) => failure.toString(),
                  'safe error',
                  isNot(contains('PRIVATE_PLATFORM_DETAIL')),
                ),
          ),
        );
        expect(calls.map((call) => call.method), [operation]);
      },
    );
  }
}
