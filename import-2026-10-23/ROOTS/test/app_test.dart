import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roots_app/src/app.dart';
import 'package:roots_app/src/beej_character.dart';
import 'package:roots_app/src/farmer_community.dart';
import 'package:roots_app/src/copy.dart';
import 'package:roots_app/src/sketch.dart';

BeejPose petPose(WidgetTester tester) => tester
    .widget<BeejCharacter>(
      find.descendant(
        of: find.byKey(const ValueKey('farm-mascot')),
        matching: find.byType(BeejCharacter),
      ),
    )
    .pose;

Future<void> phoneSize(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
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
      await tester.tap(find.byKey(const ValueKey('bottom-tab-4')));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('farmer-signout')));
      expect(find.byKey(const ValueKey('welcome-screen')), findsOneWidget);
    },
  );

  testWidgets('farmer can save a story and find it in Saved', (tester) async {
    await phoneSize(tester);
    await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
    await tapVisible(tester, find.byKey(const ValueKey('save-1')));
    await tester.tap(find.byKey(const ValueKey('bottom-tab-3')));
    await tester.pumpAndSettle();
    expect(find.text('Mohan Singh'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('save-1')));
    expect(find.text('A good story is worth keeping.'), findsOneWidget);
  });

  testWidgets(
    'left swipe advances, right swipe returns and crop selection resets the deck',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
      await tester.pumpAndSettle();
      expect(find.text('1 / 6'), findsOneWidget);
      final deckBounds = tester.getRect(find.byType(PageView));
      final firstBounds = tester.getRect(
        find.byKey(const ValueKey('experience-1')),
      );
      final nextBounds = tester.getRect(
        find.byKey(const ValueKey('experience-2')),
      );
      expect(firstBounds.left, closeTo(deckBounds.left + 1, 1));
      expect(nextBounds.left, lessThan(deckBounds.right - 8));
      expect(nextBounds.left, greaterThan(firstBounds.right));
      await tester.drag(find.byType(PageView), const Offset(-280, 0));
      await tester.pumpAndSettle();
      expect(find.text('2 / 6'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(280, 0));
      await tester.pumpAndSettle();
      expect(find.text('1 / 6'), findsOneWidget);
      await tester.drag(
        find.byType(PageView),
        const Offset(-280, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('2 / 6'), findsOneWidget);
      await tester.drag(
        find.byType(PageView),
        const Offset(280, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('1 / 6'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('crop-apple')));
      expect(find.text('1 / 1'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('experience-3'))).width,
        closeTo(tester.getSize(find.byType(PageView)).width - 2, 1),
      );
      expect(find.text('A day in the apple orchard.'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('show-all-crops')));
      expect(find.text('1 / 6'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('story-next')));
      expect(find.text('2 / 6'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('crop-wheat')));
      expect(find.text('1 / 2'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-280, 0));
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);
    },
  );

  testWidgets('floating Beej opens a placeholder and returns to stories', (
    tester,
  ) async {
    await phoneSize(tester);
    await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
    await tapVisible(tester, find.byKey(const ValueKey('farm-mascot')));
    expect(find.text('Beej, your farm buddy'), findsOneWidget);
    expect(find.text('Chat is coming soon.'), findsOneWidget);
    await tapVisible(tester, find.text('Back to stories'));
    expect(find.text('Chat is coming soon.'), findsNothing);
    expect(find.text('1 / 6'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('beej-chat-open')));
    expect(find.text('Beej, your farm buddy'), findsOneWidget);
    await tapVisible(tester, find.text('Back to stories'));
  });

  testWidgets(
    'five destinations, friends shortcut and post tab keep sharing available',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
      expect(find.text('Share your first experience'), findsNothing);
      expect(find.byKey(const ValueKey('farmer-top-friends')), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        expect(find.byKey(ValueKey('bottom-tab-$i')), findsOneWidget);
      }
      expect(find.text('Help'), findsNothing);
      for (final key in ['bottom-tab-2']) {
        await tapVisible(tester, find.byKey(ValueKey(key)));
        expect(find.text('Your first experience'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }
      await tapVisible(tester, find.byKey(const ValueKey('bottom-tab-1')));
      expect(find.text('Choose your crop'), findsOneWidget);
      expect(find.byKey(const ValueKey('farm-mascot')), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('browse-rice')));
      expect(find.text('Rice stories'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
    },
  );

  testWidgets('borrow requests persist and appear as general notifications', (
    tester,
  ) async {
    await phoneSize(tester);
    await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
    await tapVisible(tester, find.byKey(const ValueKey('lease-open')));
    await tapVisible(tester, find.text('Request to borrow').first);
    expect(find.text('Request saved'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('notifications-open')));
    expect(find.text('Borrow request saved'), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('notifications-read-all')),
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey('notifications-schemes')),
    );
    expect(find.text('No scheme alerts yet'), findsOneWidget);
    expect(find.text('Borrow request saved'), findsNothing);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('notifications-general')),
    );
    expect(find.text('Borrow request saved'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('lease-open')));
    expect(find.text('Request saved'), findsOneWidget);
  });

  testWidgets(
    'offer validates inputs and adds an item to the local lease list',
    (tester) async {
      await phoneSize(tester);
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
      await tapVisible(tester, find.byKey(const ValueKey('lease-open')));
      await tapVisible(tester, find.byKey(const ValueKey('offer-item')));
      await tapVisible(tester, find.byKey(const ValueKey('lease-item-submit')));
      expect(find.text('Enter an item name.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('lease-item-name')),
        'Seed drill',
      );
      await tester.enterText(
        find.byKey(const ValueKey('lease-item-rate')),
        '300',
      );
      await tapVisible(tester, find.byKey(const ValueKey('lease-item-submit')));
      expect(find.text('Seed drill'), findsOneWidget);
      expect(find.text('₹300 / day'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.byKey(const ValueKey('farmer-top-friends')),
      );
      expect(find.text('Mohan Singh'), findsOneWidget);
    },
  );

  testWidgets('friend requests save once and show in general updates', (
    tester,
  ) async {
    await phoneSize(tester);
    await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
    await tapVisible(tester, find.byKey(const ValueKey('farmer-top-friends')));
    await tapVisible(tester, find.byKey(const ValueKey('friend-request-0')));
    expect(find.text('Request saved'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('notifications-open')));
    expect(find.text('Friend request saved'), findsOneWidget);
  });

  for (final hindi in [false, true]) {
    for (final size in [const Size(320, 640), const Size(844, 390)]) {
      testWidgets('community pages fit $size with large text, Hindi=$hindi', (
        tester,
      ) async {
        await phoneSize(tester, size: size);
        final demo = CommunityDemo();
        for (final section in CommunitySection.values) {
          await tester.pumpWidget(
            MaterialApp(
              theme: organicTheme(),
              builder: (context, child) => CopyScope(
                copy: Copy(hindi),
                toggle: () {},
                child: MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.5)),
                  child: child!,
                ),
              ),
              home: CommunityScreen(
                key: ValueKey(section),
                section: section,
                demo: demo,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (section == CommunitySection.notifications) {
            await tapVisible(
              tester,
              find.byKey(const ValueKey('notifications-schemes')),
            );
            expect(tester.takeException(), isNull);
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        demo.dispose();
      });
    }
  }

  testWidgets(
    'Beej blinks, moves separate parts and varies body-tap reactions',
    (tester) async {
      await phoneSize(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
      final before = petPose(tester);
      var mostClosed = 0.0;
      var mostOpen = 1.0;
      for (var i = 0; i < 55; i++) {
        await tester.pump(const Duration(milliseconds: 120));
        final pose = petPose(tester);
        if (pose.blink > mostClosed) mostClosed = pose.blink;
        if (pose.blink < mostOpen) mostOpen = pose.blink;
      }
      expect(mostClosed, greaterThan(.9));
      expect(mostOpen, lessThan(.1));
      expect(petPose(tester).leftArm, isNot(closeTo(before.leftArm, .001)));
      expect(petPose(tester).rightLeaf, isNot(closeTo(before.rightLeaf, .001)));
      await tester.tap(find.byKey(const ValueKey('farm-mascot')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(petPose(tester).joy, greaterThan(.2));
      expect(find.text('Beej, your farm buddy'), findsOneWidget);
      await tester.tap(find.text('Back to stories'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await tester.tap(find.byKey(const ValueKey('farm-mascot')));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(petPose(tester).wink, greaterThan(.5));
      expect(find.text('Beej, your farm buddy'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'holding folds leaves and closes eyes, stroking wobbles the pet',
    (tester) async {
      await phoneSize(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
      final centre = tester.getCenter(
        find.byKey(const ValueKey('farm-mascot')),
      );
      final hold = await tester.startGesture(centre);
      await tester.pump(const Duration(milliseconds: 650));
      expect(petPose(tester).blink, greaterThan(.95));
      expect(petPose(tester).fold, greaterThan(.7));
      expect(petPose(tester).sit, greaterThan(.95));
      await hold.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(petPose(tester).fold, lessThan(.2));
      final stroke = await tester.startGesture(centre);
      await stroke.moveBy(const Offset(25, 0));
      await tester.pump();
      await stroke.moveBy(const Offset(12, -5));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(petPose(tester).tilt.abs(), greaterThan(.01));
      expect(petPose(tester).gaze.dx, greaterThan(.1));
      await stroke.up();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('desktop hover follows the cursor and relaxes on exit', (
    tester,
  ) async {
    await phoneSize(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pumpWidget(const RootsApp(initialScreen: AppScreen.farmer));
    final centre = tester.getCenter(find.byKey(const ValueKey('farm-mascot')));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(centre + const Offset(26, -16));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(petPose(tester).gaze.dx, greaterThan(.25));
    expect(petPose(tester).gaze.dy, lessThan(-.1));
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(petPose(tester).gaze.dx, closeTo(0, .01));
    expect(petPose(tester).gaze.dy, closeTo(0, .01));
    await mouse.removePointer();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sample contribution opens in Hindi and returns review status', (
    tester,
  ) async {
    await phoneSize(tester);
    await tester.pumpWidget(
      const RootsApp(initialScreen: AppScreen.farmer, initialHindi: true),
    );
    await tapVisible(tester, find.byKey(const ValueKey('bottom-tab-2')));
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
