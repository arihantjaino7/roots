import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:roots_app/src/app.dart';
import 'package:roots_app/src/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android connected farmer submission and Beej', (tester) async {
    Future<void> waitFor(Finder target) async {
      for (int i = 0; i < 150; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (target.evaluate().isNotEmpty) return;
      }
      throw TestFailure('Timed out waiting for $target');
    }

    Future<void> tap(Finder target) async {
      await waitFor(target);
      await tester.ensureVisible(target);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 400));
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await tester.pumpWidget(RootsApp(api: RootsApi()));
    await waitFor(find.byKey(const ValueKey('welcome-start')));
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot('01-welcome');
    await tap(find.byKey(const ValueKey('welcome-start')));
    final suffix = DateTime.now().millisecondsSinceEpoch.toString();
    await tester.enterText(
      find.byKey(const ValueKey('name-field')),
      'Demo farmer',
    );
    await tester.enterText(
      find.byKey(const ValueKey('phone-field')),
      '9${suffix.substring(suffix.length - 9)}',
    );
    await tester.enterText(
      find.byKey(const ValueKey('village-field')),
      'Ludhiana',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));
    await tap(find.byKey(const ValueKey('register-submit')));
    await waitFor(find.byKey(const ValueKey('verification-code')));
    await tester.enterText(
      find.byKey(const ValueKey('verification-code')),
      '123456',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tap(find.byKey(const ValueKey('verify-submit')));
    await waitFor(find.byKey(const ValueKey('crop-search')));
    await tester.pump(const Duration(seconds: 1));
    await binding.takeScreenshot('02-farmer-home');
    await tap(find.byTooltip('Save story').first);
    await tap(find.byKey(const ValueKey('bottom-tab-2')));
    await waitFor(find.byKey(const ValueKey('compose-title')));
    await tester.enterText(
      find.byKey(const ValueKey('compose-title')),
      'My Android field diary',
    );
    await tester.enterText(
      find.byKey(const ValueKey('compose-body')),
      'I recorded my crop observations this week and photographed the same row each morning.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));
    await binding.takeScreenshot('03-real-experience');
    await tap(find.byKey(const ValueKey('compose-submit')));
    await waitFor(find.byKey(const ValueKey('crop-search')));
    for (
      int i = 0;
      i < 60 && find.byType(SnackBar).evaluate().isNotEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tap(find.byKey(const ValueKey('bottom-tab-4')));
    await tap(find.textContaining('My experiences ·'));
    await waitFor(find.text('Waiting for review'));
    await binding.takeScreenshot('04-persisted-pending');
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 300));
    await tap(find.byKey(const ValueKey('bottom-tab-0')));
    await tap(find.byKey(const ValueKey('beej-chat-open')));
    await tap(find.text('How do I share an experience?'));
    await waitFor(find.textContaining('Tap Post in the bottom bar.'));
    await binding.takeScreenshot('05-beej-answer');
    await tap(find.byTooltip('Close'));
    await tap(find.byKey(const ValueKey('farmer-top-friends')));
    await waitFor(find.textContaining('Sample communities ·'));
    await tester.pump(const Duration(seconds: 2));
    await binding.takeScreenshot('06-community-map');
    await tester.pageBack();
    expect(tester.takeException(), isNull);
  });
  testWidgets('Android admin restores role and reviews a submission', (
    tester,
  ) async {
    final api = RootsApi();
    final c = await api.request('POST', '/auth/start', {
      'phone': '9000000001',
      'language': 'en',
      'register': false,
    });
    final result = await api.request('POST', '/auth/verify', {
      'challengeId': c['challengeId'],
      'code': '654321',
    });
    await api.remember(result['token']);
    await tester.pumpWidget(
      RootsApp(key: const ValueKey('native-admin'), api: api),
    );
    for (
      int i = 0;
      i < 100 && find.text('Community care.').evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Community care.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot('07-admin-review');
    final approvals = find.byWidgetPredicate(
      (w) => w is FilledButton && w.key.toString().contains('live-approve-'),
    );
    expect(approvals, findsWidgets);
    final reviewedKey = tester.widget(approvals.first).key!;
    final reviewButton = find.byKey(reviewedKey);
    await Scrollable.ensureVisible(tester.element(reviewButton), alignment: .2);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(reviewButton);
    for (int i = 0; i < 100 && reviewButton.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(reviewButton, findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Android Hindi entry respects large system type', (tester) async {
    await (await SharedPreferences.getInstance()).clear();
    await tester.pumpWidget(
      RootsApp(
        key: const ValueKey('native-hindi'),
        api: RootsApi(),
        initialHindi: true,
      ),
    );
    for (
      int i = 0;
      i < 100 && find.byKey(const ValueKey('welcome-start')).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot('08-hindi-entry');
    expect(find.text('शुरू करें'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
