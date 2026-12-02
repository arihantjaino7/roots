import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'copy.dart';

// Organic reference study: warm cream, forest green and a little fresh lime.
const paper = Color(0xFFF5EBD8);
const ink = Color(0xFF29441F);
const mutedInk = Color(0xFF5D6B50);
const pencil = Color(0xFFADB697);
const wash = Color(0xFFE8EBCF);
const lime = Color(0xFFE0EB98);
const lightSurface = Color(0xFFFFFAEF);
const canvasColor = Color(0xFFECE8DB);
const farmAsset = 'assets/images/farm-landscape.png';

ThemeData organicTheme() => ThemeData(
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
      fontSize: 38,
      height: 1.12,
      fontWeight: FontWeight.w400,
      color: ink,
      letterSpacing: -1.6,
    ),
    headlineMedium: TextStyle(
      fontSize: 29,
      height: 1.23,
      fontWeight: FontWeight.w500,
      color: ink,
      letterSpacing: -.8,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 1.3,
      fontWeight: FontWeight.w500,
      color: ink,
      letterSpacing: -.4,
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
    filled: false,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    hintStyle: const TextStyle(color: mutedInk, fontSize: 17),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: pencil),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: pencil),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: ink, width: 1.6),
    ),
    errorMaxLines: 3,
  ),
  chipTheme: ChipThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
    side: const BorderSide(color: pencil),
    backgroundColor: Colors.transparent,
    selectedColor: ink,
  ),
  dividerTheme: const DividerThemeData(color: pencil, thickness: .7),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      foregroundColor: ink,
      minimumSize: const Size(48, 48),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  bottomSheetTheme: const BottomSheetThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
  ),
);

class RootsCard extends StatelessWidget {
  const RootsCard({
    super.key,
    required this.child,
    this.fill = Colors.transparent,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
  });
  final Widget child;
  final Color fill;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: pencil, width: .9),
    ),
    child: child,
  );
}

class RootsButton extends StatelessWidget {
  const RootsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.fresh = false,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary, fresh, compact;

  @override
  Widget build(BuildContext context) {
    final foreground = primary && !fresh ? paper : ink;
    return Semantics(
      button: true,
      child: Material(
        color: fresh
            ? lime
            : primary
            ? ink
            : Colors.transparent,
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 20,
              vertical: 15,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: fresh ? lime : ink, width: 1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 24, color: foreground),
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
                      color: foreground,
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
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.large = false, this.color = ink});
  final bool large;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.spa_outlined, size: large ? 35 : 28, color: color),
      const SizedBox(width: 7),
      Text(
        'roots',
        style: TextStyle(
          fontSize: large ? 39 : 29,
          fontWeight: FontWeight.w500,
          color: color,
          letterSpacing: -1.7,
          height: 1.1,
        ),
      ),
    ],
  );
}

class PillTag extends StatelessWidget {
  const PillTag(this.text, {super.key, this.icon, this.dark = false});
  final String text;
  final IconData? icon;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(
      border: Border.all(
        color: dark ? paper.withValues(alpha: .65) : pencil,
        width: .8,
      ),
      borderRadius: BorderRadius.circular(40),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: dark ? paper : ink),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              height: 1.4,
              fontWeight: FontWeight.w500,
              letterSpacing: .6,
              color: dark ? paper : ink,
            ),
          ),
        ),
      ],
    ),
  );
}

class OutlinedWord extends StatelessWidget {
  const OutlinedWord(
    this.text, {
    super.key,
    this.fontSize = 37,
    this.dark = false,
  });
  final String text;
  final double fontSize;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(15, 2, 15, 5),
    decoration: BoxDecoration(
      border: Border.all(color: dark ? paper : ink, width: 1),
      borderRadius: BorderRadius.circular(70),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.13,
        letterSpacing: -1,
        color: dark ? paper : ink,
      ),
    ),
  );
}

class FarmPhoto extends StatelessWidget {
  const FarmPhoto({super.key, this.height = 185, this.arch = false});
  final double height;
  final bool arch;
  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: CopyScope.of(context).copy(
      'Green crop rows in an Indian farm at sunset',
      'शाम की रोशनी में हरे-भरे भारतीय खेत',
    ),
    child: ClipRRect(
      borderRadius: arch
          ? const BorderRadius.vertical(
              top: Radius.circular(160),
              bottom: Radius.circular(20),
            )
          : BorderRadius.circular(20),
      child: Image.asset(
        farmAsset,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        alignment: const Alignment(0, .35),
        filterQuality: FilterQuality.medium,
      ),
    ),
  );
}

class CropArtwork extends StatelessWidget {
  const CropArtwork({super.key, this.height = 140, this.rice = false});
  final double height;
  final bool rice;
  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: rice
        ? CopyScope.of(context).copy('Rice crop illustration', 'धान का चित्र')
        : CopyScope.of(
            context,
          ).copy('Wheat crop illustration', 'गेहूँ का चित्र'),
    child: Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: rice ? wash : const Color(0xFFEDE6C4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: CustomPaint(painter: _CropPainter(rice)),
    ),
  );
}

/// A code-native botanical illustration, separate from the landscape photo.
class _CropPainter extends CustomPainter {
  const _CropPainter(this.rice);
  final bool rice;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 340, size.height / 160);
    canvas.drawCircle(
      const Offset(267, 76),
      52,
      Paint()..color = rice ? lime : const Color(0xFFDEDFA2),
    );
    canvas.drawOval(const Rect.fromLTWH(-40, 103, 290, 130), pen);
    canvas.drawOval(const Rect.fromLTWH(92, 127, 310, 100), pen);
    for (var i = 0; i < 5; i++) {
      final x = 113.0 + i * 25;
      final top = 25.0 + (i.isEven ? 0 : 13);
      final stem = Path()
        ..moveTo(x + 6, 163)
        ..quadraticBezierTo(x - 5, 103, x, top);
      canvas.drawPath(stem, pen);
      for (var j = 0; j < 5; j++) {
        final y = top + 10 + j * 12;
        final length = rice ? 15.0 : 10.0;
        final left = Path()
          ..moveTo(x, y + 10)
          ..quadraticBezierTo(x - length - 8, y + 4, x - length, y - 4)
          ..quadraticBezierTo(x + 2, y, x, y + 10);
        final right = Path()
          ..moveTo(x, y + 13)
          ..quadraticBezierTo(x + length + 8, y + 5, x + length, y - 4)
          ..quadraticBezierTo(x - 1, y + 2, x, y + 13);
        final fill = Paint()
          ..color = rice ? ink.withValues(alpha: .85) : const Color(0xFFAC9B48);
        canvas.drawPath(left, fill);
        canvas.drawPath(right, fill);
      }
      final leaf = Path()
        ..moveTo(x + 3, 145)
        ..quadraticBezierTo(x - 33, 124, x - 31, 102)
        ..quadraticBezierTo(x + 6, 117, x + 3, 145);
      canvas.drawPath(leaf, Paint()..color = ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CropPainter oldDelegate) => oldDelegate.rice != rice;
}

class OrganicHeader extends StatelessWidget {
  const OrganicHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.count,
  });
  final String eyebrow, title, subtitle;
  final int? count;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(count == null ? 23 : 18),
    decoration: const BoxDecoration(
      color: ink,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(24),
        topRight: Radius.circular(65),
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PillTag(eyebrow, dark: true),
        SizedBox(height: count == null ? 18 : 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: count == null ? 30 : 27,
                  height: 1.15,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -1,
                  color: paper,
                ),
              ),
            ),
            if (count != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  count!.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    fontSize: 48,
                    height: 1.1,
                    fontWeight: FontWeight.w300,
                    color: lime,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: count == null ? 14 : 10),
        Text(
          subtitle,
          style: const TextStyle(color: paper, fontSize: 16, height: 1.5),
        ),
      ],
    ),
  );
}

class BotanicalMark extends StatelessWidget {
  const BotanicalMark({super.key, this.size = 40});
  final double size;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -math.pi / 12,
    child: Icon(Icons.spa_outlined, size: size, color: ink),
  );
}
