import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roots_app/src/app.dart';
import 'package:roots_app/src/api.dart';

const sample = {
  'id': 'story-one',
  'crop': 'wheat',
  'title': 'Field diary',
  'body': 'I photographed my crop every morning this week.',
  'name': 'Test farmer',
  'village': 'Demo village',
  'status': 'approved',
  'reason': '',
  'language': 'en',
  'sample': false,
};
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> size(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  testWidgets(
    'connected OTP signs in and empty search results are recoverable',
    (t) async {
      await size(t);
      final api = RootsApi(
        client: MockClient((r) async {
          final path = r.url.path;
          final result = path.endsWith('/auth/start')
              ? {'challengeId': 'challenge', 'demoCode': '123456'}
              : path.endsWith('/auth/verify')
              ? {
                  'token': 'session',
                  'user': {
                    'id': 'farmer',
                    'name': 'Test farmer',
                    'village': 'Demo village',
                    'role': 'farmer',
                    'language': 'en',
                  },
                }
              : path.endsWith('/posts/mine') || path.endsWith('/saved')
              ? []
              : path.endsWith('/posts')
              ? [sample]
              : {};
          return http.Response(
            jsonEncode(result),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      await t.pumpWidget(RootsApp(api: api));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const ValueKey('welcome-login')));
      await t.tap(find.byKey(const ValueKey('welcome-login')));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('phone-field')),
        '9876543210',
      );
      await t.tap(find.byKey(const ValueKey('login-submit')));
      await t.pumpAndSettle();
      expect(find.textContaining('Verification code: 123456'), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('verification-code')),
        '123456',
      );
      await t.tap(find.byKey(const ValueKey('verify-submit')));
      await t.pumpAndSettle();
      expect(api.token, 'session');
      expect(find.text('Field diary'), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('crop-search')),
        'no such story',
      );
      await t.pumpAndSettle();
      expect(
        find.text('No stories found. Try another crop or search.'),
        findsOneWidget,
      );
      await t.enterText(find.byKey(const ValueKey('crop-search')), '');
      await t.pumpAndSettle();
      expect(find.text('Field diary'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('SMS delivery hides the code and still signs in', (t) async {
    await size(t);
    final api = RootsApi(
      client: MockClient((r) async {
        final path = r.url.path;
        final result = path.endsWith('/auth/start')
            ? {'challengeId': 'challenge', 'delivery': 'sms', 'expiresIn': 300}
            : path.endsWith('/auth/verify')
            ? {
                'token': 'session',
                'user': {
                  'id': 'farmer',
                  'name': 'Test farmer',
                  'village': 'Demo village',
                  'role': 'farmer',
                  'language': 'en',
                },
              }
            : path.endsWith('/posts') ||
                  path.endsWith('/posts/mine') ||
                  path.endsWith('/saved')
            ? []
            : {};
        return http.Response(
          jsonEncode(result),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await t.pumpWidget(RootsApp(api: api));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('welcome-login')));
    await t.tap(find.byKey(const ValueKey('welcome-login')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('phone-field')), '9876543210');
    await t.tap(find.byKey(const ValueKey('login-submit')));
    await t.pumpAndSettle();
    expect(find.textContaining('We sent a 6-digit code by SMS.'), findsOneWidget);
    expect(find.textContaining('Verification code:'), findsNothing);
    expect(find.textContaining('null'), findsNothing);
    await t.enterText(
      find.byKey(const ValueKey('verification-code')),
      '482913',
    );
    await t.tap(find.byKey(const ValueKey('verify-submit')));
    await t.pumpAndSettle();
    expect(api.token, 'session');
    expect(t.takeException(), isNull);
  });
  testWidgets('API error preserves sign-in and offers retry', (t) async {
    await size(t);
    final api = RootsApi(
      client: MockClient(
        (r) async =>
            http.Response('{"message":"This number has not joined yet."}', 404),
      ),
    );
    await t.pumpWidget(RootsApp(api: api));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('welcome-login')));
    await t.tap(find.byKey(const ValueKey('welcome-login')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('phone-field')), '9888800099');
    await t.tap(find.byKey(const ValueKey('login-submit')));
    await t.pumpAndSettle();
    expect(find.text('This number has not joined yet.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    await t.tap(find.text('Change details'));
    await t.pumpAndSettle();
    expect(find.text('9888800099'), findsOneWidget);
  });
  test(
    'API reports connection failures and preserves authorization header',
    () async {
      final api = RootsApi(
        client: MockClient((r) async {
          expect(r.headers['Authorization'], 'Bearer test');
          throw Exception('offline');
        }),
      );
      api.token = 'test';
      await expectLater(
        api.request('GET', '/posts'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('Cannot reach ROOTS'),
          ),
        ),
      );
      api.close();
    },
  );
}
