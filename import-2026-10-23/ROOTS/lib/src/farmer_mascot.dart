import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'beej_character.dart';
import 'copy.dart';
import 'sketch.dart';

enum BeejReaction { hop, wink, wave, ruffle, sit, stretch, curious, celebrate }

/// A jointed pixel companion that opens chat on a tap and reacts to touch.
class FarmerMascot extends StatefulWidget {
  const FarmerMascot({
    super.key,
    this.onTap,
    this.showChatButton = true,
    this.characterSize = const Size(94, 87),
  });
  final VoidCallback? onTap;
  final bool showChatButton;
  final Size characterSize;

  @override
  State<FarmerMascot> createState() => _FarmerMascotState();
}

class _FarmerMascotState extends State<FarmerMascot>
    with TickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  );
  late final _reaction = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
    value: 1,
  );
  late final _look = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    value: 1,
  );
  BeejReaction _acting = BeejReaction.hop;
  Offset _gazeFrom = Offset.zero, _gazeTarget = Offset.zero;
  bool _reducedMotion = false, _pressed = false, _resting = false;
  bool _hovered = false, _petting = false;
  double _petLean = 0;
  int _touches = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _idle.stop();
      _reaction.value = 1;
      _look.value = 1;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _reaction.dispose();
    _look.dispose();
    super.dispose();
  }

  Offset get _gaze => Offset.lerp(
    _gazeFrom,
    _gazeTarget,
    Curves.easeOut.transform(_look.value),
  )!;

  void _lookAt(Offset point) {
    final width = math.max(105.0, widget.characterSize.width);
    final next = Offset(
      ((point.dx - width / 2) / (width / 2)).clamp(-1.0, 1.0),
      ((point.dy - widget.characterSize.height / 2) /
              (widget.characterSize.height / 2))
          .clamp(-1.0, 1.0),
    );
    _moveEyes(next);
  }

  void _moveEyes(Offset next) {
    final previous = _gaze;
    setState(() {
      _gazeFrom = previous;
      _gazeTarget = next;
    });
    if (_reducedMotion) {
      _look.value = 1;
    } else {
      _look.forward(from: 0);
    }
  }

  void _play(BeejReaction next) {
    setState(() => _acting = next);
    if (_reducedMotion) {
      _reaction.value = 1;
      return;
    }
    _reaction.duration = Duration(
      milliseconds: switch (next) {
        BeejReaction.wink => 650,
        BeejReaction.hop => 750,
        BeejReaction.curious => 800,
        BeejReaction.wave => 1000,
        BeejReaction.ruffle => 1050,
        BeejReaction.sit => 1000,
        BeejReaction.stretch => 850,
        BeejReaction.celebrate => 1200,
      },
    );
    _reaction.forward(from: 0);
  }

  void _touch(Offset point) {
    setState(() => _pressed = false);
    _lookAt(point);
    final width = math.max(105.0, widget.characterSize.width);
    final y = point.dy / widget.characterSize.height;
    final x = point.dx / width;
    if (y < .30) {
      _play(BeejReaction.ruffle);
    } else if (x < .27 || x > .73) {
      _play(BeejReaction.wave);
    } else {
      _touches++;
      _play(switch (_touches % 3) {
        1 => BeejReaction.hop,
        2 => BeejReaction.wink,
        _ => BeejReaction.celebrate,
      });
    }
    widget.onTap?.call();
  }

  double _pulse(double time, double start, double length) {
    final u = (time - start) / length;
    return u <= 0 || u >= 1 ? 0 : math.sin(u * math.pi);
  }

  double _blink(double time, double start) {
    final u = (time - start) / .25;
    if (u <= 0 || u >= 1) return 0;
    if (u < .28) return u / .28;
    if (u < .58) return 1;
    return (1 - u) / .42;
  }

  BeejPose get _pose {
    final t = _reducedMotion ? 0.0 : _idle.value * 22;
    final u = _reducedMotion ? 1.0 : _reaction.value;
    final act = math.sin(u * math.pi);
    final ring = math.sin(u * math.pi * 7) * math.pow(1 - u, 2);
    final breath = math.sin(t * math.pi * 2 / 3.4);
    final idleSit = _pulse(t, 11.4, 3.1) * .65;
    var blink = 0.0;
    for (final start in [1.8, 5.2, 5.55, 9.6, 14.1, 18.4]) {
      blink = math.max(blink, _blink(t, start));
    }
    var sit = _resting ? 1.0 : idleSit;
    var wink = 0.0;
    var joy = 0.0;
    var y = breath * .35;
    var tilt = (_hovered ? _gaze.dx * .045 : 0.0) + _petLean * .10;
    var squash = breath * .009 + (_pressed ? .06 : 0);
    var leftArm = .055 * math.sin(t * 2.2);
    var rightArm = -.065 * math.sin(t * 1.9 + .7) - .65 * _pulse(t, 7.7, 1.5);
    var leftLeaf = .075 * math.sin(t * 3.1);
    var rightLeaf = .09 * math.sin(t * 2.6 + .8);
    var fold = 0.0;
    var leftFoot = 0.0, rightFoot = 0.0;

    switch (_acting) {
      case BeejReaction.hop:
        y -= act * 5;
        tilt += ring * .07;
        squash += math.sin(u * math.pi * 2) * .065;
        leftArm += act * .4;
        rightArm -= act * .4;
        joy = act;
        leftLeaf += ring * .2;
        rightLeaf -= ring * .25;
      case BeejReaction.wink:
        wink = _pulse(u, .08, .65);
        tilt += act * .075;
        rightArm -= act * .7;
        rightLeaf += ring * .2;
      case BeejReaction.wave:
        rightArm -= act * .9 + ring * .5;
        leftArm += act * .12;
        tilt -= act * .045;
        joy = act * .6;
      case BeejReaction.ruffle:
        leftLeaf += ring * .7;
        rightLeaf -= ring * .58;
        fold += act * .38;
        tilt += ring * .07;
        blink = math.max(blink, act * .45);
      case BeejReaction.sit:
        sit = math.max(sit, act);
      case BeejReaction.stretch:
        y -= act * 1.7;
        tilt += ring * .08;
        squash -= act * .07;
        leftArm += act * .55;
        rightArm -= act * .6;
        leftLeaf += ring * .22;
        rightLeaf -= ring * .26;
      case BeejReaction.curious:
        tilt += act * .08;
        rightArm -= act * .5;
        leftLeaf += act * .15;
      case BeejReaction.celebrate:
        y -= math.sin(u * math.pi * 2).abs() * 5;
        tilt += ring * .10;
        leftArm += act * .8 + ring * .3;
        rightArm -= act * .9 - ring * .3;
        leftFoot = math.max(0.0, math.sin(u * math.pi * 4)) * 1.5;
        rightFoot = math.max(0.0, -math.sin(u * math.pi * 4)) * 1.5;
        joy = act;
        leftLeaf += ring * .4;
        rightLeaf -= ring * .4;
    }
    if (_petting) {
      tilt += math.sin(t * 11) * .055;
      leftLeaf += math.sin(t * 13) * .22;
      rightLeaf += math.sin(t * 11 + 1) * .25;
      leftArm += math.sin(t * 9) * .2;
      rightArm -= math.sin(t * 8) * .2;
    }
    fold += sit * .8;
    blink = math.max(blink, _resting ? 1 : sit * .7);
    leftArm -= sit * .16;
    rightArm += sit * .16;
    return BeejPose(
      blink: blink.clamp(0.0, 1.0),
      wink: wink.clamp(0.0, 1.0),
      gaze: _gaze,
      bodyY: y,
      tilt: tilt,
      squash: squash,
      leftArm: leftArm,
      rightArm: rightArm,
      leftLeaf: leftLeaf,
      rightLeaf: rightLeaf,
      fold: fold.clamp(0.0, 1.0),
      sit: sit,
      joy: joy,
      leftFoot: leftFoot,
      rightFoot: rightFoot,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final chatHeight = math.max(
      24.0,
      MediaQuery.textScalerOf(context).scale(11) * 1.2 + 4,
    );
    return SizedBox(
      width: math.max(105.0, widget.characterSize.width),
      height:
          widget.characterSize.height +
          (widget.showChatButton ? chatHeight : 0),
      child: Column(
        children: [
          Semantics(
            button: true,
            label: widget.onTap != null
                ? c('Open Beej chat', 'बीज से बात करें')
                : c('Play with Beej', 'बीज से खेलें'),
            hint: widget.onTap != null
                ? c(
                    'Tap to ask a question; hold or stroke to play',
                    'सवाल के लिए छुएँ; खेलने के लिए दबाएँ या सहलाएँ',
                  )
                : c(
                    'Tap, hold or gently stroke',
                    'छुएँ, दबाएँ या धीरे से सहलाएँ',
                  ),
            onTap: () => _touch(
              Offset(
                math.max(105.0, widget.characterSize.width) / 2,
                widget.characterSize.height / 2,
              ),
            ),
            onLongPress: () => _play(BeejReaction.sit),
            excludeSemantics: true,
            child: MouseRegion(
              cursor: widget.onTap != null
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              onEnter: (event) {
                setState(() => _hovered = true);
                _lookAt(event.localPosition);
                if (!_resting && !_petting) _play(BeejReaction.curious);
              },
              onHover: (event) {
                if (event.kind == PointerDeviceKind.mouse) {
                  _lookAt(event.localPosition);
                }
              },
              onExit: (_) {
                setState(() => _hovered = false);
                _moveEyes(Offset.zero);
              },
              child: GestureDetector(
                key: ValueKey(
                  widget.showChatButton ? 'farm-mascot' : 'beej-chat-avatar',
                ),
                behavior: HitTestBehavior.opaque,
                onTapDown: (event) {
                  setState(() => _pressed = true);
                  _lookAt(event.localPosition);
                },
                onTapUp: (event) => _touch(event.localPosition),
                onTapCancel: () => setState(() => _pressed = false),
                // The chat button responds on release without waiting for a
                // second tap; its in-sheet avatar retains double-tap play.
                onDoubleTap: widget.onTap == null
                    ? () {
                        setState(() => _pressed = false);
                        _play(BeejReaction.celebrate);
                      }
                    : null,
                onLongPressStart: (_) {
                  setState(() {
                    _pressed = false;
                    _resting = true;
                  });
                  _play(BeejReaction.sit);
                },
                onLongPressEnd: (_) {
                  setState(() => _resting = false);
                  _moveEyes(Offset.zero);
                  _play(BeejReaction.stretch);
                },
                onLongPressCancel: () {
                  if (_resting) {
                    setState(() => _resting = false);
                    _play(BeejReaction.stretch);
                  }
                },
                onPanStart: (_) {
                  setState(() {
                    _pressed = false;
                    _petting = true;
                  });
                  _play(BeejReaction.ruffle);
                },
                onPanUpdate: (event) {
                  _lookAt(event.localPosition);
                  setState(() {
                    _petLean = (_petLean + event.delta.dx * .035).clamp(
                      -1.0,
                      1.0,
                    );
                  });
                },
                onPanEnd: (_) {
                  setState(() {
                    _petting = false;
                    _petLean = 0;
                  });
                  _moveEyes(Offset.zero);
                  _play(BeejReaction.stretch);
                },
                onPanCancel: () {
                  setState(() {
                    _petting = false;
                    _petLean = 0;
                    _pressed = false;
                  });
                },
                child: SizedBox(
                  width: math.max(105.0, widget.characterSize.width),
                  height: widget.characterSize.height,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_idle, _reaction, _look]),
                    builder: (context, _) => Center(
                      child: BeejCharacter(
                        pose: _pose,
                        size: widget.characterSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.showChatButton)
            Semantics(
              button: true,
              onTap: widget.onTap,
              label: c(
                'Ask Beej, your farming companion',
                'अपने खेती साथी बीज से पूछें',
              ),
              excludeSemantics: true,
              child: Material(
                color: lightSurface,
                shape: StadiumBorder(
                  side: BorderSide(color: pencil, width: .7),
                ),
                child: InkWell(
                  key: const ValueKey('beej-chat-open'),
                  onTap: widget.onTap,
                  customBorder: const StadiumBorder(),
                  child: SizedBox(
                    height: chatHeight,
                    width: 76,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded, size: 13),
                        const SizedBox(width: 5),
                        Text(
                          c('Ask', 'पूछें'),
                          style: const TextStyle(fontSize: 11, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
