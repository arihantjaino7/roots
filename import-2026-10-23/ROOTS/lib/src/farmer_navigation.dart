import 'package:flutter/material.dart';

import 'copy.dart';
import 'sketch.dart';

enum FarmTab { home, crops, post, saved, me }

/// Five simple destinations, with an icon-only active pill like a chat app.
class FarmerNavigation extends StatelessWidget {
  const FarmerNavigation({
    super.key,
    required this.selected,
    required this.onTap,
  });
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final labels = [
      c('Home', 'होम'),
      c('Crops', 'फसल'),
      c('Post', 'जोड़ें'),
      c('Saved', 'सहेजे'),
      c('Me', 'मैं'),
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: paper,
        border: Border(top: BorderSide(color: pencil, width: .7)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final tab in FarmTab.values)
                Expanded(
                  child: Semantics(
                    button: true,
                    onTap: () => onTap(tab.index),
                    selected: selected == tab.index,
                    label: labels[tab.index],
                    excludeSemantics: true,
                    child: InkWell(
                      key: ValueKey('bottom-tab-${tab.index}'),
                      onTap: () => onTap(tab.index),
                      borderRadius: BorderRadius.circular(18),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 63),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 55,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: tab == FarmTab.post
                                    ? ink
                                    : selected == tab.index
                                    ? lime
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: FarmGlyph(
                                tab: tab,
                                color: tab == FarmTab.post ? paper : ink,
                                size: tab == FarmTab.post ? 28 : 25,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              labels[tab.index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: selected == tab.index
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Original canvas icons share round strokes and a leaf detail.
class FarmGlyph extends StatelessWidget {
  const FarmGlyph({
    super.key,
    required this.tab,
    this.color = ink,
    this.size = 26,
  });
  final FarmTab tab;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _FarmGlyphPainter(tab, color)),
  );
}

class _FarmGlyphPainter extends CustomPainter {
  const _FarmGlyphPainter(this.tab, this.color);
  final FarmTab tab;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28, size.height / 28);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), pen);
    void leaf(double x, double y, bool right) {
      final d = right ? 1.0 : -1.0;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 8 * d, y + 1, x + 8 * d, y - 7)
          ..quadraticBezierTo(x + 1 * d, y - 8, x, y)
          ..close(),
        pen,
      );
    }

    switch (tab) {
      case FarmTab.home:
        canvas.drawPath(
          Path()
            ..moveTo(3, 12)
            ..lineTo(14, 3)
            ..lineTo(25, 12),
          pen,
        );
        canvas.drawPath(
          Path()
            ..moveTo(6, 11)
            ..lineTo(6, 24)
            ..lineTo(22, 24)
            ..lineTo(22, 11),
          pen,
        );
        line(14, 23, 14, 15);
        leaf(14, 19, true);
      case FarmTab.crops:
        line(14, 25, 14, 8);
        leaf(14, 13, true);
        leaf(14, 20, false);
        canvas.drawPath(
          Path()
            ..moveTo(5, 26)
            ..quadraticBezierTo(14, 22, 23, 26),
          pen,
        );
      case FarmTab.post:
        line(14, 5, 14, 23);
        line(5, 14, 23, 14);
      case FarmTab.saved:
        canvas.drawPath(
          Path()
            ..moveTo(7, 4)
            ..lineTo(21, 4)
            ..lineTo(21, 25)
            ..lineTo(14, 20)
            ..lineTo(7, 25)
            ..close(),
          pen,
        );
        line(14, 16, 14, 10);
        canvas.drawPath(
          Path()
            ..moveTo(14, 12)
            ..quadraticBezierTo(19, 12, 18, 8)
            ..quadraticBezierTo(14, 7, 14, 12),
          pen,
        );
      case FarmTab.me:
        canvas.drawCircle(const Offset(14, 11), 4, pen);
        canvas.drawPath(
          Path()
            ..moveTo(8, 7)
            ..quadraticBezierTo(14, -1, 20, 7),
          pen,
        );
        line(5, 7, 23, 7);
        canvas.drawPath(
          Path()
            ..moveTo(5, 25)
            ..quadraticBezierTo(5, 18, 14, 18)
            ..quadraticBezierTo(23, 18, 23, 25)
            ..close(),
          pen,
        );
    }
  }

  @override
  bool shouldRepaint(_FarmGlyphPainter oldDelegate) =>
      oldDelegate.tab != tab || oldDelegate.color != color;
}
