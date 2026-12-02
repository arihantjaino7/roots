import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roots_app/src/app.dart';

Future<void> phoneSize(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in {
      'RootsSans': 'assets/fonts/NotoSansDevanagari.ttf',
      'Kalam': 'assets/fonts/Kalam-Regular.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final loader = FontLoader(font.key)..addFont(rootBundle.load(font.value));
      await loader.load();
    }
  });
  testWidgets(
    'opening routes to registration, login and separate admin entry',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(const RootsApp());
      await tapVisible(tester, find.byKey(const ValueKey('welcome-start')));
      expect(find.byKey(const ValueKey('register-screen')), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('welcome-login')));
      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('admin-entry')));
      expect(find.text('ADMIN SIGN IN'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('phone-field')),
        '9876543210',
      );
      await tapVisible(tester, find.byKey(const ValueKey('login-submit')));
      expect(find.byKey(const ValueKey('admin-screen')), findsOneWidget);
      expect(find.byKey(const ValueKey('farmer-screen')), findsNothing);
    },
  );

  testWidgets(
    'login validates number and keeps entered text across a language change',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.login));
      await tapVisible(tester, find.byKey(const ValueKey('login-submit')));
      expect(
        find.text('Enter a valid 10-digit Indian mobile number.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('phone-field')),
        '9876543210',
      );
      await tester.tap(find.byKey(const ValueKey('language-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('9876543210'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('login-submit')));
      expect(find.byKey(const ValueKey('farmer-screen')), findsOneWidget);
      expect(find.text('हमारे खेतों से'), findsOneWidget);
    },
  );

  testWidgets(
    'registration requires name and number, village is optional, then signs out',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(
        const RootsApp(initialScreen: AppScreen.register),
      );
      await tapVisible(tester, find.byKey(const ValueKey('register-submit')));
      expect(find.text('Tell us your name.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('name-field')), 'Kiran');
      await tester.enterText(
        find.byKey(const ValueKey('phone-field')),
        '9876543210',
      );
      await tapVisible(tester, find.byKey(const ValueKey('register-submit')));
      expect(find.text('Namaste, Kiran!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bottom-tab-2')));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('farmer-signout')));
      expect(find.byKey(const ValueKey('welcome-screen')), findsOneWidget);
    },
  );

  testWidgets('farmer can save a story and find it in Saved', (tester) async {
    await phoneSize(tester);
    await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
    await tapVisible(tester, find.byKey(const ValueKey('save-1')));
    await tester.tap(find.byKey(const ValueKey('bottom-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Mohan Singh'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('save-1')));
    expect(find.text('A good story is worth keeping.'), findsOneWidget);
  });

  testWidgets('sample contribution opens in Hindi and returns review status', (
    tester,
  ) async {
    await phoneSize(tester);
    await tester.pumpWidget(
      const RootsApp(initialScreen: AppScreen.farmer, initialHindi: true),
    );
    await tapVisible(tester, find.byKey(const ValueKey('share-open')));
    await tapVisible(tester, find.text('उदाहरण की फोटो जोड़ें'));
    await tapVisible(tester, find.text('समीक्षा के लिए नमूना भेजें'));
    expect(find.text('1 नमूना समीक्षा के लिए भेजा'), findsOneWidget);
  });

  testWidgets(
    'admin can approve and request a specific change, updating the queue',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.admin));
      await tapVisible(tester, find.byKey(const ValueKey('approve-1')));
      expect(find.text('1 experiences waiting for a look.'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('changes-2')));
      await tapVisible(tester, find.text('Please add a clearer photo'));
      expect(find.text('All caught up.'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('review-filter-1')));
      expect(find.text('Mohan Singh'), findsOneWidget);
      expect(find.text('Sunita Devi'), findsNothing);
      await tapVisible(tester, find.byKey(const ValueKey('review-filter-2')));
      expect(find.text('Sunita Devi'), findsOneWidget);
      expect(find.text('Please add a clearer photo'), findsOneWidget);
    },
  );

  for (final hindi in [false, true]) {
    for (final page in AppScreen.values) {
      testWidgets(
        '${page.name} has no layout overflow at 320px / 150% type / ${hindi ? 'Hindi' : 'English'}',
        (tester) async {
          await phoneSize(tester, size: const Size(320, 640));
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            RootsApp(initialScreen: page, initialHindi: hindi),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('desktop review desk opens every core screen', (tester) async {
    await phoneSize(tester, size: const Size(1440, 1000));
    await tester.pumpWidget(const RootsApp());
    for (final page in AppScreen.values) {
      await tester.tap(find.byKey(ValueKey('preview-${page.name}')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('${page.name}-screen')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
