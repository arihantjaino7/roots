import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'copy.dart';

const paper = Color(0xFFFFFDF7);
const ink = Color(0xFF303A30);
const mutedInk = Color(0xFF62685D);
const pencil = Color(0xFFABAFA0);
const wash = Color(0xFFE9EDDF);
const canvasColor = Color(0xFFF1F0E8);

ThemeData sketchTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: ink,
    primary: ink,
    surface: paper,
    onSurface: ink,
  ),
  scaffoldBackgroundColor: paper,
  fontFamily: 'RootsSans',
  textTheme: const TextTheme(
    displaySmall: TextStyle(
      fontFamily: 'Kalam',
      fontSize: 36,
      height: 1.15,
      fontWeight: FontWeight.w700,
      color: ink,
      letterSpacing: -1.3,
    ),
    headlineMedium: TextStyle(
      fontSize: 29,
      height: 1.22,
      fontWeight: FontWeight.w700,
      color: ink,
      letterSpacing: -.8,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 1.3,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    bodyLarge: TextStyle(fontSize: 18, height: 1.5, color: ink),
    bodyMedium: TextStyle(fontSize: 16, height: 1.5, color: ink),
    bodySmall: TextStyle(fontSize: 13, height: 1.5, color: mutedInk),
    labelLarge: TextStyle(
      fontSize: 17,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: paper,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    hintStyle: const TextStyle(color: mutedInk, fontSize: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: pencil),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: pencil),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: ink, width: 2),
    ),
    errorMaxLines: 3,
  ),
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
);

class SketchBox extends StatelessWidget {
  const SketchBox({
    super.key,
    required this.child,
    this.fill = paper,
    this.padding = const EdgeInsets.all(18),
    this.radius = 14,
  });
  final Widget child;
  final Color fill;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _PencilBorder(radius),
    child: Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    ),
  );
}

class _PencilBorder extends CustomPainter {
  const _PencilBorder(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ink.withValues(alpha: .6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      paint,
    );
    paint
      ..color = pencil.withValues(alpha: .5)
      ..strokeWidth = .65;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          1.8,
          1.2,
          math.max(0, size.width - 3.2),
          math.max(0, size.height - 2.7),
        ),
        Radius.circular(radius + 1),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_PencilBorder oldDelegate) => radius != oldDelegate.radius;
}

class PaperButton extends StatelessWidget {
  const PaperButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: primary ? ink : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 18,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: ink, width: 1.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 24, color: primary ? paper : ink),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: compact ? 16 : 18,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: primary ? paper : ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.large = false});
  final bool large;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.grass_rounded, size: large ? 40 : 30),
      const SizedBox(width: 7),
      Text(
        'roots',
        style: TextStyle(
          fontSize: large ? 39 : 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
          height: 1.1,
        ),
      ),
    ],
  );
}

class PaperTag extends StatelessWidget {
  const PaperTag(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: wash,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 5)],
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: .3,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Original vector line drawing; deterministic so tests and previews match.
class FarmDrawing extends StatelessWidget {
  const FarmDrawing({super.key, this.height = 190, this.crop = false});
  final double height;
  final bool crop;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: crop
        ? CopyScope.of(context).copy(
            'Pencil drawing of a wheat field',
            'गेहूँ के खेत का पेंसिल चित्र',
          )
        : CopyScope.of(context).copy(
            'Pencil drawing of two farmers in a field',
            'खेत में दो किसानों का पेंसिल चित्र',
          ),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _FarmPainter(crop)),
    ),
  );
}

class _FarmPainter extends CustomPainter {
  const _FarmPainter(this.crop);
  final bool crop;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 340, size.height / 200);
    final pen = Paint()
      ..color = ink
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), pen);
    void path(List<Offset> points) {
      final p = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        p.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(p, pen);
    }

    canvas.drawCircle(const Offset(268, 37), 19, pen);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      line(
        268 + 27 * math.cos(angle),
        37 + 27 * math.sin(angle),
        268 + 32 * math.cos(angle),
        37 + 32 * math.sin(angle),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(12, 112)
        ..quadraticBezierTo(100, 82, 177, 110)
        ..quadraticBezierTo(242, 84, 329, 107),
      pen,
    );
    pen.color = pencil;
    for (var i = 0; i < 7; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(42 + i * 40, 111)
          ..quadraticBezierTo(10 + i * 46, 150, -15 + i * 63, 195),
        pen,
      );
    }
    pen.color = ink;
    if (crop) {
      for (var i = 0; i < 5; i++) {
        final x = 105.0 + i * 31;
        line(x, 183, x - 8, 91 + i * 4);
        for (var j = 0; j < 4; j++) {
          final y = 109.0 + j * 12 + i * 4;
          path([
            Offset(x - 6, y + 12),
            Offset(x - 20, y - 3),
            Offset(x - 7, y + 2),
            Offset(x + 5, y - 10),
            Offset(x - 6, y + 12),
          ]);
        }
      }
    } else {
      // A simple village home, a tree and two farmers.
      path([
        const Offset(24, 104),
        const Offset(24, 77),
        const Offset(49, 57),
        const Offset(76, 76),
        const Offset(76, 104),
      ]);
      line(16, 79, 49, 52);
      line(49, 52, 84, 79);
      canvas.drawRect(const Rect.fromLTWH(43, 84, 13, 21), pen);
      line(308, 113, 308, 73);
      canvas.drawPath(
        Path()
          ..moveTo(306, 88)
          ..cubicTo(270, 85, 287, 52, 302, 57)
          ..cubicTo(303, 37, 330, 42, 328, 63)
          ..cubicTo(348, 72, 331, 91, 309, 86),
        pen,
      );
      void farmer(double x, double y, bool tall) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 22, height: 27),
          pen,
        );
        canvas.drawPath(
          Path()
            ..moveTo(x - 14, y - 6)
            ..quadraticBezierTo(x - 5, y - 25, x + 13, y - 9)
            ..lineTo(x + 16, y - 4)
            ..lineTo(x - 14, y - 4),
          pen,
        );
        path([
          Offset(x - 9, y + 15),
          Offset(x - 19, y + 28),
          Offset(x - 16, y + 64),
          Offset(x + 18, y + 64),
          Offset(x + 14, y + 26),
          Offset(x + 7, y + 15),
        ]);
        path([
          Offset(x - 18, y + 29),
          Offset(x - 30, y + 50),
          Offset(x - 15, y + 54),
        ]);
        path([
          Offset(x + 16, y + 28),
          Offset(x + 31, y + 45),
          Offset(x + 40, y + 31),
        ]);
        path([
          Offset(x - 10, y + 65),
          Offset(x - 10, y + 92),
          Offset(x - 20, y + 94),
        ]);
        path([
          Offset(x + 12, y + 65),
          Offset(x + 15, y + 91),
          Offset(x + 24, y + 92),
        ]);
        if (tall) {
          line(x + 40, y + 29, x + 39, y + 95);
        }
        line(x - 1, y + 2, x + 2, y + 2);
      }

      farmer(143, 76, true);
      farmer(209, 88, false);
    }
    pen
      ..color = pencil
      ..strokeWidth = .7;
    for (var i = 0; i < 15; i++) {
      line(13 + i * 23, 192, 22 + i * 23, 184);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FarmPainter oldDelegate) => oldDelegate.crop != crop;
}
