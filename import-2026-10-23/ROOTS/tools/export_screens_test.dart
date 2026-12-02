// flutter test tools/export_screens_test.dart
// Captures the implemented Flutter screens, then paints the review board.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roots_app/src/app.dart';
import 'package:roots_app/src/beej_character.dart';
import 'package:roots_app/src/farmer_home.dart';
import 'package:roots_app/src/sketch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'export the organic screens and reference-inspired review board',
    (tester) async {
      for (final font in {
        'RootsSans': 'assets/fonts/NotoSansDevanagari.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        final loader = FontLoader(font.key)
          ..addFont(rootBundle.load(font.value));
        await loader.load();
      }
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final output = Directory('design/organic-v2');
      final captures = <ui.Image>[];
      await tester.runAsync(() => output.create(recursive: true));
      for (final page in AppScreen.values) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: ValueKey('capture-${page.name}'),
            child: RootsApp(key: ValueKey(page), initialScreen: page),
          ),
        );
        await tester.runAsync(() async {
          for (final asset in [
            farmAsset,
            for (final crop in farmerCrops) crop.photo,
          ]) {
            await precacheImage(
              AssetImage(asset),
              tester.element(find.byType(Scaffold).first),
            );
          }
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(ValueKey('capture-${page.name}')),
        );
        final capture = await boundary.toImage();
        captures.add(capture);
        await tester.runAsync(() async {
          final png = await capture.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '${output.path}/0${page.index + 1}-${page.name}.png',
          ).writeAsBytes(png!.buffer.asUint8List());
        });
      }
      await tester.runAsync(() async {
        final bytes = await rootBundle.load(farmAsset);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(),
        );
        final landscape = (await codec.getNextFrame()).image;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        const width = 2142.0, height = 1220.0;
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, width, height),
          Paint()..color = paper,
        );
        paintImage(
          canvas: canvas,
          rect: const Rect.fromLTWH(0, 120, width, 1000),
          image: landscape,
          fit: BoxFit.cover,
          alignment: const Alignment(0, .7),
        );
        canvas.drawRect(
          const Rect.fromLTWH(0, 120, width, 1000),
          Paint()..color = ink.withValues(alpha: .3),
        );
        void text(
          String label,
          double x,
          double y,
          double size, {
          Color color = ink,
          FontWeight weight = FontWeight.w400,
        }) {
          final painter = TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(
                fontFamily: 'RootsSans',
                fontSize: size,
                color: color,
                fontWeight: weight,
                letterSpacing: -.4,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: width - 96);
          painter.paint(canvas, Offset(x, y));
        }

        text('roots', 48, 30, 45, weight: FontWeight.w500);
        canvas.drawLine(
          const Offset(205, 35),
          const Offset(205, 85),
          Paint()
            ..color = pencil
            ..strokeWidth = 1,
        );
        text('GOOD THINGS TAKE ROOT.', 240, 38, 32);
        text(
          '02 / ORGANIC STUDY     ·     FLUTTER + DART',
          1430,
          48,
          16,
          color: mutedInk,
        );
        const labels = [
          'OPENING',
          'LOGIN',
          'REGISTER',
          'FARMER DASHBOARD',
          'ADMIN DASHBOARD',
        ];
        for (var i = 0; i < captures.length; i++) {
          final x = 48.0 + i * 414;
          text(
            '0${i + 1}  /  ${labels[i]}',
            x,
            151,
            17,
            color: paper,
            weight: FontWeight.w500,
          );
          const y = 198.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 5, y - 5, 400, 910),
              const Radius.circular(32),
            ),
            Paint()..color = const Color(0xFF152410),
          );
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 390, 900),
            const Radius.circular(26),
          );
          canvas.save();
          canvas.clipRRect(rect);
          canvas.drawImage(captures[i], Offset(x, y), Paint());
          canvas.restore();
        }
        text('CREAM. FOREST. A FRESH START.', 48, 1152, 23);
        text(
          'SIMPLE STEPS  /  LARGE BUTTONS  /  HINDI + ENGLISH',
          750,
          1159,
          17,
          color: mutedInk,
        );
        text('UI DEMO · SAMPLE CONTENT', 1705, 1159, 15, color: mutedInk);
        final picture = recorder.endRecording();
        final board = await picture.toImage(width.toInt(), height.toInt());
        final png = await board.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '${output.path}/roots-organic-board.png',
        ).writeAsBytes(png!.buffer.asUint8List());
        board.dispose();
        picture.dispose();
        landscape.dispose();
        codec.dispose();
      });
      for (final capture in captures) {
        capture.dispose();
      }
    },
  );

  testWidgets('export the pixel Beej pose board', (tester) async {
    tester.view.physicalSize = const Size(800, 260);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final font = FontLoader('RootsSans')
      ..addFont(rootBundle.load('assets/fonts/NotoSansDevanagari.ttf'));
    await font.load();
    const poses = [
      BeejPose(),
      BeejPose(blink: 1, leftLeaf: .08, rightLeaf: -.08),
      BeejPose(rightArm: -1, leftArm: .15, joy: .7, tilt: -.04),
      BeejPose(blink: 1, fold: .9, sit: 1, leftArm: -.15, rightArm: .15),
    ];
    const labels = ['Idle', 'Blink', 'Wave', 'Rest'];
    await tester.pumpWidget(
      MaterialApp(
        theme: organicTheme(),
        home: RepaintBoundary(
          key: const ValueKey('beej-pose-board'),
          child: Scaffold(
            body: ColoredBox(
              color: paper,
              child: Row(
                children: [
                  for (var i = 0; i < poses.length; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BeejCharacter(
                            pose: poses[i],
                            size: const Size(180, 190),
                          ),
                          Text(labels[i], style: const TextStyle(fontSize: 18)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('beej-pose-board')),
    );
    final image = await boundary.toImage();
    await tester.runAsync(() async {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        'verification/beej-pixel-poses.png',
      ).writeAsBytes(png!.buffer.asUint8List());
    });
    image.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
