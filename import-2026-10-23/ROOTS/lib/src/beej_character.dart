import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Each channel drives its own piece of the small pixel puppet.
@immutable
class BeejPose {
  const BeejPose({
    this.blink = 0,
    this.wink = 0,
    this.gaze = Offset.zero,
    this.bodyY = 0,
    this.tilt = 0,
    this.squash = 0,
    this.leftArm = 0,
    this.rightArm = 0,
    this.leftLeaf = 0,
    this.rightLeaf = 0,
    this.fold = 0,
    this.sit = 0,
    this.joy = 0,
    this.leftFoot = 0,
    this.rightFoot = 0,
  });

  final double blink, wink, bodyY, tilt, squash;
  final double leftArm, rightArm, leftLeaf, rightLeaf, fold;
  final double sit, joy, leftFoot, rightFoot;
  final Offset gaze;
}

/// Original native artwork: stepped outlines, a seed shell and leaf crown.
/// No bitmap scaling or image-generation asset is used for this character.
class BeejCharacter extends StatelessWidget {
  const BeejCharacter({
    super.key,
    this.pose = const BeejPose(),
    this.size = const Size(94, 88),
  });
  final BeejPose pose;
  final Size size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size.width,
    height: size.height,
    child: CustomPaint(painter: BeejCharacterPainter(pose)),
  );
}

class BeejCharacterPainter extends CustomPainter {
  const BeejCharacterPainter(this.pose);
  final BeejPose pose;

  static const outline = Color(0xFF423F2C);
  static const shell = Color(0xFFAB9874);
  static const shellLight = Color(0xFFC7B58B);
  static const shellDark = Color(0xFF827351);
  static const face = Color(0xFFF5EBD8);
  static const leafGreen = Color(0xFF9EBB69);
  static const leafLight = Color(0xFFDCE99B);
  static const leafDark = Color(0xFF627E40);
  static const eyeInk = Color(0xFF302F27);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 72, size.height / 72);
    canvas.translate(
      (size.width - 72 * scale) / 2,
      (size.height - 72 * scale) / 2,
    );
    canvas.scale(scale);
    final fill = Paint()..isAntiAlias = false;
    void rect(double x, double y, double w, double h, Color color) {
      fill.color = color;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), fill);
    }

    void shape(List<Offset> points, Color color) {
      final path = Path()..addPolygon(points, true);
      fill.color = color;
      canvas.drawPath(path, fill);
    }

    // Feet stay grounded while the shell compresses and the arms swing.
    rect(20, 65, 32, 2, const Color(0x1F423F2C));
    void foot(double x, double lift) {
      final y = 61 - lift;
      rect(x + 2, y - 1, 10, 5, outline);
      rect(x, y + 2, 14, 5, outline);
      rect(x + 2, y + 1, 9, 3, shellDark);
      rect(x + 2, y + 4, 10, 1, shellLight);
    }

    foot(19, pose.leftFoot);
    foot(40, pose.rightFoot);

    canvas.save();
    canvas.translate(36, 59 + pose.bodyY + pose.sit * 3);
    canvas.rotate(pose.tilt);
    canvas.scale(
      1 + pose.squash * .5 + pose.sit * .025,
      1 - pose.squash - pose.sit * .055,
    );
    canvas.translate(-36, -59);

    // Hands have separate shoulder pivots and can wave without rotating eyes.
    void hand(bool left, double angle) {
      canvas.save();
      canvas.translate(left ? 19 : 53, 40);
      canvas.rotate(angle);
      if (!left) canvas.scale(-1, 1);
      shape(const [
        Offset(0, 0),
        Offset(-5, 0),
        Offset(-5, 3),
        Offset(-9, 3),
        Offset(-9, 11),
        Offset(-6, 11),
        Offset(-6, 14),
        Offset(0, 14),
        Offset(2, 11),
        Offset(2, 3),
      ], outline);
      rect(-5, 3, 5, 8, shell);
      rect(-7, 5, 3, 5, shellLight);
      rect(-4, 2, 5, 3, leafDark);
      rect(-3, 3, 3, 1, leafGreen);
      canvas.restore();
    }

    hand(true, pose.leftArm);
    hand(false, pose.rightArm);

    shape(const [
      Offset(21, 20),
      Offset(27, 20),
      Offset(27, 17),
      Offset(45, 17),
      Offset(45, 20),
      Offset(51, 20),
      Offset(51, 24),
      Offset(55, 24),
      Offset(55, 54),
      Offset(51, 54),
      Offset(51, 60),
      Offset(21, 60),
      Offset(21, 56),
      Offset(17, 56),
      Offset(17, 26),
      Offset(21, 26),
    ], outline);
    shape(const [
      Offset(23, 22),
      Offset(29, 22),
      Offset(29, 19),
      Offset(43, 19),
      Offset(43, 22),
      Offset(49, 22),
      Offset(49, 26),
      Offset(53, 26),
      Offset(53, 52),
      Offset(49, 52),
      Offset(49, 58),
      Offset(23, 58),
      Offset(23, 54),
      Offset(19, 54),
      Offset(19, 28),
      Offset(23, 28),
    ], shell);
    rect(23, 22, 25, 3, shellLight);
    rect(20, 29, 3, 23, shellLight);
    rect(49, 29, 4, 23, shellDark);
    rect(24, 56, 25, 2, shellDark);
    rect(25, 24, 22, 3, shellDark);

    // An inset, almost square cream face echoes the quiet reference expression.
    shape(const [
      Offset(24, 28),
      Offset(48, 28),
      Offset(48, 30),
      Offset(51, 30),
      Offset(51, 51),
      Offset(48, 51),
      Offset(48, 54),
      Offset(24, 54),
      Offset(24, 51),
      Offset(22, 51),
      Offset(22, 31),
      Offset(24, 31),
    ], outline);
    rect(25, 30, 22, 22, face);
    rect(24, 32, 25, 18, face);
    rect(26, 30, 19, 2, const Color(0xFFFFF7E4));
    rect(24, 47, 5, 3, const Color(0xFFE3AE9D));
    rect(44, 47, 5, 3, const Color(0xFFE3AE9D));

    void eye(double x, double shut) {
      final gx = pose.gaze.dx.clamp(-1.0, 1.0) * 1.5;
      final gy = pose.gaze.dy.clamp(-1.0, 1.0) * 1.2;
      if (shut > .82) {
        rect(x - 1, 43, 6, 1.5, eyeInk);
        if (pose.joy > .3) rect(x, 42, 4, 1, eyeInk);
      } else {
        final height = 6.5 * (1 - shut * .9);
        rect(x + gx, 39 + gy + (6.5 - height) / 2, 4.2, height, eyeInk);
        if (shut < .35) {
          rect(x + gx + 1, 40 + gy, 1, 1.5, const Color(0xFFFFF7E4));
        }
      }
    }

    eye(27, math.max(pose.blink, pose.wink));
    eye(42, pose.blink);
    if (pose.joy > .35) {
      rect(33, 47, 1, 2, eyeInk);
      rect(39, 47, 1, 2, eyeInk);
      rect(34, 49, 5, 1, eyeInk);
      rect(35, 50, 3, 1, const Color(0xFFE3AE9D));
    } else {
      rect(35, 48, 3, 1, eyeInk);
      rect(34, 47, 1, 1, eyeInk);
      rect(38, 47, 1, 1, eyeInk);
    }

    // Leaf crown: both leaves bend around their own bases, then relax/fold.
    void leaf(bool left, double angle) {
      canvas.save();
      canvas.translate(left ? 35 : 37, 21);
      canvas.rotate(angle + (left ? -1 : 1) * pose.fold * .8);
      if (!left) canvas.scale(-1, 1);
      shape(const [
        Offset(0, 0),
        Offset(-4, -2),
        Offset(-8, -2),
        Offset(-8, -4),
        Offset(-12, -4),
        Offset(-12, -10),
        Offset(-9, -10),
        Offset(-9, -12),
        Offset(-4, -12),
        Offset(-4, -10),
        Offset(-1, -10),
        Offset(-1, -6),
        Offset(1, -6),
        Offset(1, -1),
      ], outline);
      shape(const [
        Offset(-1, -2),
        Offset(-7, -4),
        Offset(-10, -5),
        Offset(-10, -9),
        Offset(-8, -9),
        Offset(-8, -10),
        Offset(-5, -10),
        Offset(-5, -8),
        Offset(-3, -8),
        Offset(-3, -5),
      ], leafGreen);
      rect(-9, -8, 4, 2, leafLight);
      rect(-5, -5, 3, 1, leafDark);
      canvas.restore();
    }

    leaf(true, pose.leftLeaf);
    leaf(false, pose.rightLeaf);
    rect(35, 18, 3, 5, leafDark);

    // Small farm-patch stitching, not a text label.
    rect(27, 55, 3, 1, leafGreen);
    rect(28, 54, 1, 3, leafDark);
    rect(44, 55, 3, 1, shellLight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BeejCharacterPainter oldDelegate) =>
      oldDelegate.pose != pose;
}
