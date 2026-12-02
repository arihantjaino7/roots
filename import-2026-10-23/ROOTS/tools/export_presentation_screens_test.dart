// Exports actual ROOTS widgets for the classroom screenshot pack; no app changes.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roots_app/src/app.dart';
import 'package:roots_app/src/farmer_home.dart';
import 'package:roots_app/src/sketch.dart';

void main() {
  testWidgets('capture latest main features for presentation', (tester) async {
    const iphone = bool.fromEnvironment('IPHONE_FRAME');
    final output = Directory(iphone ? 'handoff/.iphone-capture-2026-10-24' : 'handoff/ROOTS-UI-Screenshots-2026-10-24');
    await tester.runAsync(() => output.create(recursive: true));
    for (final entry in {
      'RootsSans': 'assets/fonts/NotoSansDevanagari.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
    }.entries) {
      await (FontLoader(
        entry.key,
      )..addFont(rootBundle.load(entry.value))).load();
    }
    tester.view.physicalSize = iphone ? const Size(430, 839) : const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final shots = <String, ui.Image>{};
    final labels = <String, String>{};
    Future<void> open(AppScreen screen) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('presentation-capture'),
          child: RootsApp(key: UniqueKey(), initialScreen: screen),
        ),
      );
      await tester.runAsync(() async {
        final context = tester.element(find.byType(Scaffold).first);
        for (final asset in [
          farmAsset,
          for (final crop in farmerCrops) crop.photo,
        ]) {
          await precacheImage(AssetImage(asset), context);
        }
      });
      await tester.pumpAndSettle();
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> keyTap(String key) => tap(find.byKey(ValueKey(key)));
    Future<void> back() async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name, String label) async {
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('presentation-capture')),
      );
      final image = await boundary.toImage(pixelRatio: 3);
      shots[name] = image;
      labels[name] = label;
      await tester.runAsync(() async {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '${output.path}/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
      });
    }

    await open(AppScreen.welcome);
    await capture('01-welcome', 'Welcome');
    await open(AppScreen.login);
    await capture('02-login', 'Simple mobile login');
    await open(AppScreen.register);
    await capture('03-register', 'Farmer registration');
    await open(AppScreen.farmer);
    await capture('04-home', 'Home & next-story preview');
    await keyTap('bottom-tab-1');
    await capture('05-crops', 'Choose a crop');
    await keyTap('browse-wheat');
    await capture('06-wheat-stories', 'Crop-specific stories');
    await keyTap('bottom-tab-0');
    await keyTap('lease-open');
    await tap(find.text('Request to borrow').first);
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await capture('07-lease-borrow', 'Lease / Borrow');
    await keyTap('offer-item');
    await capture('08-offer-item', 'Offer your equipment');
    await tap(find.text('Cancel'));
    await back();
    await keyTap('notifications-open');
    await capture('09-notifications-general', 'General notifications');
    await keyTap('notifications-schemes');
    await capture('10-government-schemes', 'Government schemes');
    await back();
    await keyTap('farmer-top-friends');
    await keyTap('friend-request-0');
    await capture('11-add-friends', 'Connect with farmers');
    await back();
    await keyTap('bottom-tab-2');
    await tap(find.text('Try a sample voice note'));
    await capture('12-share-experience', 'Share an experience');
    await tap(find.byTooltip('Close'));
    await keyTap('save-1');
    await keyTap('bottom-tab-3');
    await capture('13-saved-stories', 'Saved stories');
    await keyTap('bottom-tab-4');
    await capture('14-profile', 'My profile & language');
    await keyTap('bottom-tab-0');
    await keyTap('farm-mascot');
    await capture('15-beej-chat', 'Beej chat layout');
    await tap(find.text('Back to stories'));
    await keyTap('language-toggle');
    await capture('16-hindi-home', 'Hindi interface');
    await open(AppScreen.admin);
    await capture('17-admin-review', 'Admin review queue');

    Future<void> board(String name, String heading, List<String> names) async {
      const cellW = 420.0, cellH = 1040.0, margin = 48.0;
      const width = margin * 2 + cellW * 4;
      final rows = (names.length / 4).ceil();
      final height = 160 + rows * cellH + 64;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(paper, BlendMode.src);
      void text(
        String value,
        double x,
        double y,
        double size, {
        Color color = ink,
      }) {
        final painter = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: 'RootsSans',
              fontSize: size,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        )..layout(maxWidth: width - margin * 2);
        painter.paint(canvas, Offset(x, y));
      }

      text('roots  /  $heading', margin, 28, 34);
      text(
        'Latest Flutter UI  ·  24 October 2026  ·  Frontend demo',
        margin,
        82,
        19,
        color: mutedInk,
      );
      for (var i = 0; i < names.length; i++) {
        final x = margin + (i % 4) * cellW;
        final y = 154 + (i ~/ 4) * cellH;
        text(labels[names[i]]!, x, y, 19);
        final rect = Rect.fromLTWH(x, y + 42, 390, 900);
        final outer = RRect.fromRectAndRadius(
          rect.inflate(3),
          const Radius.circular(24),
        );
        canvas.drawRRect(outer, Paint()..color = ink);
        canvas.save();
        canvas.clipRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(22)),
        );
        paintImage(
          canvas: canvas,
          rect: rect,
          image: shots[names[i]]!,
          fit: BoxFit.contain,
        );
        canvas.restore();
      }
      text(
        'Actual app screenshots · schemes / chat are unconnected layouts; actions use local sample data.',
        margin,
        height - 44,
        17,
        color: mutedInk,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(width.toInt(), height.toInt());
      await tester.runAsync(() async {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '${output.path}/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
      });
      image.dispose();
      picture.dispose();
    }

    await board('OVERVIEW-1-main-features', 'Main features', [
      '04-home',
      '05-crops',
      '07-lease-borrow',
      '08-offer-item',
      '09-notifications-general',
      '10-government-schemes',
      '11-add-friends',
      '15-beej-chat',
    ]);
    await board('OVERVIEW-2-farmer-journey', 'Farmer journey', [
      '01-welcome',
      '02-login',
      '03-register',
      '06-wheat-stories',
      '12-share-experience',
      '13-saved-stories',
      '16-hindi-home',
      '17-admin-review',
    ]);
    for (final image in shots.values) {
      image.dispose();
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
