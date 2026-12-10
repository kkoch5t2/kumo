import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// What Kumo is feeling or doing. Each mood has its own face, pose, motion,
/// idle gestures and little effects, and the face morphs between moods.
enum Mood { calm, happy, joy, cheer, wow, sad, think, listen, speak, sleepy }

/// One-shot gestures layered on top of the mood's continuous motion.
enum KumoAct { hop, spin, wiggle, pop, shake, nod, wave, stretch, giggle, yawn, lookAround, sigh }

/// Kumo, the cloud mascot.
///
/// * [mood] sets the face, pose and motion. Changing it morphs smoothly.
/// * Changing [hop] plays a gesture that fits the mood (or [act] when given).
/// * Tapping Kumo makes it react when [interactive] is true.
class Kumo extends StatefulWidget {
  const Kumo({super.key, this.mood = Mood.happy, this.size = 96, this.hop = 0, this.act, this.interactive = true, this.idle = true});
  final Mood mood;
  final double size;
  final int hop;
  final KumoAct? act;
  final bool interactive;
  final bool idle;
  @override
  State<Kumo> createState() => _KumoState();
}

/// Face and pose parameters. Everything Kumo shows is drawn from these, so
/// moods can be blended instead of snapping from one drawing to another.
class _Face {
  const _Face({
    this.eyeOpen = 1,
    this.smileEyes = 0,
    this.brow = 0,
    this.browUp = 0,
    this.curve = .6,
    this.open = .1,
    this.width = 1,
    this.cheek = .7,
    this.armL = 0,
    this.armR = 0,
    this.tilt = 0,
    this.gloom = 0,
    this.gazeX = 0,
    this.gazeY = 0,
  });
  final double eyeOpen, smileEyes, brow, browUp, curve, open, width, cheek, armL, armR, tilt, gloom, gazeX, gazeY;

  _Face lerp(_Face o, double k) {
    double l(double a, double b) => a + (b - a) * k;
    return _Face(
      eyeOpen: l(eyeOpen, o.eyeOpen),
      smileEyes: l(smileEyes, o.smileEyes),
      brow: l(brow, o.brow),
      browUp: l(browUp, o.browUp),
      curve: l(curve, o.curve),
      open: l(open, o.open),
      width: l(width, o.width),
      cheek: l(cheek, o.cheek),
      armL: l(armL, o.armL),
      armR: l(armR, o.armR),
      tilt: l(tilt, o.tilt),
      gloom: l(gloom, o.gloom),
      gazeX: l(gazeX, o.gazeX),
      gazeY: l(gazeY, o.gazeY),
    );
  }

  static _Face of(Mood m) => switch (m) {
    Mood.calm => const _Face(eyeOpen: .82, curve: .45, open: 0, width: .8, cheek: .5),
    Mood.happy => const _Face(eyeOpen: 1, curve: .85, open: .2, cheek: .8, armL: .15, armR: .15),
    Mood.joy => const _Face(smileEyes: 1, curve: 1, open: .9, width: 1.15, cheek: 1, armL: 1, armR: 1),
    Mood.cheer => const _Face(smileEyes: 1, curve: 1, open: .7, width: 1.1, cheek: 1, armL: .9, armR: .9),
    Mood.wow => const _Face(eyeOpen: 1.3, browUp: 1, curve: 0, open: .85, width: .68, cheek: .55, armL: .55, armR: .55),
    Mood.sad => const _Face(eyeOpen: .78, brow: 1, curve: -.75, open: 0, width: .75, cheek: .2, armL: -.35, armR: -.35, gloom: 1, gazeY: .6),
    Mood.think => const _Face(eyeOpen: .92, curve: .15, open: 0, width: .5, cheek: .45, armR: .55, gazeX: .8, gazeY: -.9, tilt: -.06),
    Mood.listen => const _Face(eyeOpen: 1.02, curve: .6, open: .05, width: .75, cheek: .65, armL: .6, tilt: .12, gazeX: -.5),
    Mood.speak => const _Face(eyeOpen: 1.04, curve: .55, open: .45, width: .9, cheek: .75, armL: .35, armR: -.15),
    Mood.sleepy => const _Face(eyeOpen: .06, curve: .25, open: 0, width: .6, cheek: .6, armL: -.2, armR: -.2, tilt: .1),
  };
}

class _P {
  _P(this.kind, this.x, this.y, this.vx, this.vy, this.life, {this.size = 1, this.rot = 0});
  final int kind; // 0 sparkle, 1 heart, 2 note, 3 z, 4 tear, 5 bang
  double x, y, vx, vy, life, rot;
  final double size;
}

class _KumoState extends State<Kumo> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _r = Random();
  Duration _last = Duration.zero;
  double t = 0;
  _Face face = const _Face();
  double blink = 1;
  double _nextBlink = 1.5, _blinkAt = -1;
  KumoAct? act;
  double actStart = 0, actDur = 1;
  double _nextIdle = 3;
  double _emit = 0;
  final parts = <_P>[];
  double _tapFace = -10; // time of last tap, for a brief happy face
  double _listen = 0;

  bool get reduce => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void initState() {
    super.initState();
    face = _Face.of(widget.mood);
    _listen = widget.mood == Mood.listen ? 1 : 0;
    _ticker = createTicker(_tick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.mood == Mood.joy || widget.mood == Mood.cheer) _play(KumoAct.hop);
      if (widget.mood == Mood.wow) _play(KumoAct.pop);
    });
  }

  @override
  void didUpdateWidget(Kumo old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) {
      switch (widget.mood) {
        case Mood.joy:
          _play(KumoAct.spin);
        case Mood.cheer:
          _play(KumoAct.hop);
        case Mood.wow:
          _play(KumoAct.pop);
        case Mood.sad:
          _play(KumoAct.sigh);
        case Mood.happy:
          if (old.mood == Mood.sleepy) _play(KumoAct.stretch);
        default:
          break;
      }
    }
    if (old.hop != widget.hop) _play(widget.act ?? _gestureFor(widget.mood));
  }

  KumoAct _gestureFor(Mood m) => switch (m) {
    Mood.joy => KumoAct.spin,
    Mood.cheer => KumoAct.hop,
    Mood.wow => KumoAct.pop,
    Mood.sad => KumoAct.shake,
    Mood.listen || Mood.speak => KumoAct.nod,
    _ => KumoAct.hop,
  };

  static const _dur = {
    KumoAct.hop: .62,
    KumoAct.spin: .95,
    KumoAct.wiggle: .6,
    KumoAct.pop: .55,
    KumoAct.shake: .6,
    KumoAct.nod: .55,
    KumoAct.wave: 1.3,
    KumoAct.stretch: 1.4,
    KumoAct.giggle: .9,
    KumoAct.yawn: 1.6,
    KumoAct.lookAround: 1.8,
    KumoAct.sigh: 1.2,
  };

  void _play(KumoAct a) {
    if (reduce) return;
    act = a;
    actStart = t;
    actDur = _dur[a]!;
    switch (a) {
      case KumoAct.spin:
        for (var i = 0; i < 10; i++) {
          final ang = i / 10 * pi * 2;
          parts.add(_P(0, 60 + cos(ang) * 40, 56 + sin(ang) * 34, cos(ang) * 28, sin(ang) * 28, .8, size: .8 + _r.nextDouble() * .6));
        }
      case KumoAct.pop:
        parts.add(_P(5, 96, 14, 0, -6, .9));
      case KumoAct.giggle:
        for (var i = 0; i < 3; i++) {
          parts.add(_P(1, 40 + _r.nextDouble() * 40, 20, (_r.nextDouble() - .5) * 30, -26 - _r.nextDouble() * 14, 1.1, size: .8 + _r.nextDouble() * .5));
        }
      default:
        break;
    }
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, .05);
    _last = now;
    t += dt;
    final m = widget.mood;

    // Face morph toward the mood (and a brief grin right after a tap).
    var target = _Face.of(m);
    if (t - _tapFace < .9) target = target.lerp(_Face.of(Mood.joy), .85);
    if (act == KumoAct.yawn) {
      final p = ((t - actStart) / actDur).clamp(0.0, 1.0);
      final y = sin(p * pi);
      target = target.lerp(const _Face(eyeOpen: .05, open: 1, width: .7, curve: 0, armL: .8, armR: .8, cheek: .5), y);
    }
    if (act == KumoAct.lookAround) {
      final p = ((t - actStart) / actDur).clamp(0.0, 1.0);
      final g = p < .5 ? -sin(p * 2 * pi) : sin((p - .5) * 2 * pi);
      target = target.lerp(_Face.of(m), 1).lerpGaze(g * .9);
    }
    if (act == KumoAct.wave) {
      final p = ((t - actStart) / actDur).clamp(0.0, 1.0);
      target = target.withArmR(1.15 + sin(p * pi * 6) * .35 * sin(p * pi));
    }
    if (act == KumoAct.stretch) {
      final p = ((t - actStart) / actDur).clamp(0.0, 1.0);
      final s = sin(p * pi);
      target = target.lerp(const _Face(eyeOpen: .1, smileEyes: 0, curve: .4, open: .5, width: .7, armL: 1.3, armR: 1.3, cheek: .6), s);
    }
    if (m == Mood.speak) {
      final talk = (sin(t * 17) * .5 + .5) * (sin(t * 5.3) * .4 + .6);
      target = target.withOpen(.15 + talk * .6);
    }
    if (m == Mood.cheer) {
      target = target.withArms(.75 + sin(t * 9) * .35, .75 - sin(t * 9) * .35);
    }
    if (m == Mood.think) {
      // eyes drift while thinking
      target = target.lerpGaze(.8 + sin(t * .9) * .25, -.9 + cos(t * .7) * .15);
    }
    final k = 1 - exp(-dt * 11);
    face = face.lerp(target, k);
    _listen += ((m == Mood.listen ? 1.0 : 0.0) - _listen) * (1 - exp(-dt * 9));

    // Blinking, with the occasional double blink. Sleepy and joyful eyes skip it.
    if (t >= _nextBlink) {
      _blinkAt = t;
      _nextBlink = t + 2.2 + _r.nextDouble() * 3.4;
      if (_r.nextDouble() < .22) _nextBlink = t + .32;
    }
    final bp = (t - _blinkAt) / .16;
    blink = bp >= 0 && bp <= 1 ? (1 - sin(bp * pi) * .92) : 1;

    // Idle gestures so Kumo never loops the same motion.
    if (widget.idle && !reduce && t >= _nextIdle && (act == null || t - actStart > actDur)) {
      final pool = switch (m) {
        Mood.calm => [KumoAct.lookAround, KumoAct.stretch, KumoAct.wiggle, KumoAct.yawn, KumoAct.lookAround],
        Mood.happy => [KumoAct.hop, KumoAct.wiggle, KumoAct.wave, KumoAct.lookAround, KumoAct.nod],
        Mood.joy => [KumoAct.spin, KumoAct.hop, KumoAct.hop, KumoAct.giggle],
        Mood.cheer => [KumoAct.hop, KumoAct.spin],
        Mood.wow => [KumoAct.pop, KumoAct.lookAround],
        Mood.sad => [KumoAct.sigh, KumoAct.lookAround],
        Mood.think => [KumoAct.nod, KumoAct.wiggle],
        Mood.listen => [KumoAct.nod, KumoAct.nod, KumoAct.wiggle],
        Mood.speak => [KumoAct.nod, KumoAct.wave],
        Mood.sleepy => [KumoAct.yawn, KumoAct.sigh],
      };
      _play(pool[_r.nextInt(pool.length)]);
      _nextIdle = t + 3.2 + _r.nextDouble() * 4.5;
    }
    if (act != null && t - actStart > actDur) act = null;

    // Mood effects.
    if (!reduce) {
      _emit += dt;
      final every = switch (m) {
        Mood.joy || Mood.cheer => .22,
        Mood.listen => .75,
        Mood.sleepy => 1.25,
        Mood.sad => 1.7,
        _ => 0.0,
      };
      if (every > 0 && _emit >= every) {
        _emit = 0;
        switch (m) {
          case Mood.joy || Mood.cheer:
            final a = _r.nextDouble() * pi * 2;
            parts.add(_P(0, 60 + cos(a) * 52, 52 + sin(a) * 40, cos(a) * 8, -10, .7 + _r.nextDouble() * .4, size: .6 + _r.nextDouble() * .7));
          case Mood.listen:
            parts.add(_P(2, 18, 40, -14 - _r.nextDouble() * 8, -22, 1.4, size: .9 + _r.nextDouble() * .3, rot: -.2));
          case Mood.sleepy:
            parts.add(_P(3, 88, 30, 9, -16, 1.8, size: .8 + _r.nextDouble() * .4));
          case Mood.sad:
            parts.add(_P(4, 47, 66, 0, 20, 1.1));
          default:
            break;
        }
      }
      for (final p in parts) {
        p.x += p.vx * dt;
        p.y += p.vy * dt;
        if (p.kind == 4) p.vy += 60 * dt;
        p.life -= dt;
      }
      parts.removeWhere((p) => p.life <= 0);
    } else {
      parts.clear();
    }
    setState(() {});
  }

  void _tap() {
    if (!widget.interactive) return;
    HapticFeedback.lightImpact();
    _tapFace = t;
    final options = [KumoAct.giggle, KumoAct.spin, KumoAct.hop, KumoAct.wiggle, KumoAct.giggle];
    _play(options[_r.nextInt(options.length)]);
    if (act != KumoAct.giggle && !reduce) {
      parts.add(_P(1, 60 + (_r.nextDouble() - .5) * 30, 22, (_r.nextDouble() - .5) * 20, -28, 1.0, size: 1));
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Continuous motion from the mood.
    final m = widget.mood;
    final r = reduce;
    double bob = 0, sway = 0, sx = 1, sy = 1, rot = face.tilt, dx = 0;
    if (!r) {
      switch (m) {
        case Mood.calm:
          bob = sin(t * 2.1) * 2.6;
          sy = 1 + sin(t * 2.1 + 1) * .012;
        case Mood.happy:
          bob = sin(t * 3.0) * 3.4;
          sway = sin(t * 1.5) * .045;
        case Mood.joy:
          final b = (t * 1.9) % 1;
          bob = -sin(b * pi).abs() * 9;
          sy = b < .12 || b > .9 ? .93 : 1.03;
          sway = sin(t * 3.8) * .07;
        case Mood.cheer:
          final b = (t * 2.6) % 1;
          bob = -sin(b * pi).abs() * 7;
          sy = b < .1 || b > .92 ? .94 : 1.02;
        case Mood.wow:
          dx = sin(t * 40) * .5;
          bob = sin(t * 2.4) * 1.5;
        case Mood.sad:
          bob = 5 + sin(t * 1.3) * 1.4;
          sy = .97 + sin(t * 1.3) * .01;
        case Mood.think:
          bob = sin(t * 1.6) * 2;
          sway = sin(t * .8) * .05;
        case Mood.listen:
          bob = sin(t * 5.6) * 1.6; // nodding to the audio
          sway = sin(t * 2.8) * .03;
        case Mood.speak:
          bob = sin(t * 8.5) * 1.2;
        case Mood.sleepy:
          bob = 3 + sin(t * 1.1) * 1.2;
          sy = 1 + sin(t * 1.1) * .035;
          sx = 1 - sin(t * 1.1) * .015;
      }
      // One-shot gesture on top.
      if (act != null) {
        final p = ((t - actStart) / actDur).clamp(0.0, 1.0);
        switch (act!) {
          case KumoAct.hop:
            bob += -sin(p * pi) * 20;
            final s = p < .14
                ? -(p / .14) * .14
                : p > .86
                ? -((1 - p) / .14) * .12
                : sin(p * pi) * .07;
            sy *= 1 + s;
            sx *= 1 - s * .8;
          case KumoAct.spin:
            bob += -sin(p * pi) * 24;
            sx *= cos(p * pi * 2);
            if (sx.abs() < .08) sx = sx.isNegative ? -.08 : .08;
          case KumoAct.wiggle:
            rot += sin(p * pi * 6) * (1 - p) * .2;
          case KumoAct.pop:
            final e = Curves.elasticOut.transform(p);
            final s = 1 + (1 - e) * -.25;
            sx *= s;
            sy *= s;
            bob += -sin(p * pi) * 6;
          case KumoAct.shake:
            dx += sin(p * pi * 6) * (1 - p) * 7;
          case KumoAct.nod:
            bob += sin(p * pi * 2).abs() * 4;
            rot += sin(p * pi * 2) * .04;
          case KumoAct.sigh:
            final s = sin(p * pi);
            sy *= 1 - s * .07;
            sx *= 1 + s * .04;
            bob += s * 3;
          case KumoAct.giggle:
            rot += sin(p * pi * 10) * (1 - p) * .09;
            bob += -sin(p * pi) * 6;
          case KumoAct.stretch:
            final s = sin(p * pi);
            sy *= 1 + s * .1;
            sx *= 1 - s * .05;
          case KumoAct.wave || KumoAct.yawn || KumoAct.lookAround:
            break;
        }
      }
      rot += sway;
    }

    final h = widget.size * .92;
    return Semantics(
      label: 'Kumo',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.interactive ? _tap : null,
        child: SizedBox(
          width: widget.size,
          height: h,
          child: CustomPaint(
            painter: _KumoPainter(
              face: face,
              blink: m == Mood.joy ? 1 : blink,
              bob: bob,
              dx: dx,
              rot: rot,
              sx: sx,
              sy: sy,
              parts: List.of(parts),
              think: m == Mood.think ? t : null,
              listen: _listen,
              talk: m == Mood.speak && !r ? t : null,
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    );
  }
}

extension on _Face {
  _Face lerpGaze(double x, [double? y]) => _Face(
    eyeOpen: eyeOpen,
    smileEyes: smileEyes,
    brow: brow,
    browUp: browUp,
    curve: curve,
    open: open,
    width: width,
    cheek: cheek,
    armL: armL,
    armR: armR,
    tilt: tilt,
    gloom: gloom,
    gazeX: x,
    gazeY: y ?? gazeY,
  );
  _Face withOpen(double o) => _Face(
    eyeOpen: eyeOpen,
    smileEyes: smileEyes,
    brow: brow,
    browUp: browUp,
    curve: curve,
    open: o,
    width: width,
    cheek: cheek,
    armL: armL,
    armR: armR,
    tilt: tilt,
    gloom: gloom,
    gazeX: gazeX,
    gazeY: gazeY,
  );
  _Face withArms(double l, double r) => _Face(
    eyeOpen: eyeOpen,
    smileEyes: smileEyes,
    brow: brow,
    browUp: browUp,
    curve: curve,
    open: open,
    width: width,
    cheek: cheek,
    armL: l,
    armR: r,
    tilt: tilt,
    gloom: gloom,
    gazeX: gazeX,
    gazeY: gazeY,
  );
  _Face withArmR(double r) => withArms(armL, r);
}

/// The cloud body as a union of puffs, in a 120 x 110 design space.
/// Kumo's body: one cumulus cloud — a puffy, bumpy crown over a soft, flat
/// base — shaded as a single volume so it reads as cloud, not as balls.
class _Puff {
  const _Puff(this.x, this.y, this.r);
  final double x, y, r;
}

const _puffs = [
  _Puff(29, 63, 16),
  _Puff(45, 43, 19),
  _Puff(67, 33, 23),
  _Puff(88, 46, 18),
  _Puff(94, 64, 15),
];

final Path _body = () {
  var p = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(13, 55, 107, 93), const Radius.circular(19)));
  for (final q in _puffs) {
    p = Path.combine(PathOperation.union, p, Path()..addOval(Rect.fromCircle(center: Offset(q.x, q.y), radius: q.r)));
  }
  return p;
}();

class _KumoPainter extends CustomPainter {
  _KumoPainter({
    required this.face,
    required this.blink,
    required this.bob,
    required this.dx,
    required this.rot,
    required this.sx,
    required this.sy,
    required this.parts,
    required this.think,
    required this.dark,
    this.listen = 0,
    this.talk,
  });
  final _Face face;
  final double blink, bob, dx, rot, sx, sy;
  final List<_P> parts;
  final double? think;
  final bool dark;
  final double listen;
  final double? talk;

  static const ink = Color(0xFF1A2342);
  static const outline = Color(0xFFB9C8EE);

  // Palette: warm white light, lavender-blue shade, sky bounce from below.
  Color get _lit => Color.lerp(const Color(0xFFFFFFFF), const Color(0xFFF1F3F7), face.gloom * .7)!;
  Color get _mid => Color.lerp(const Color(0xFFF2F5FF), const Color(0xFFDDE2EC), face.gloom * .7)!;
  Color get _shade => Color.lerp(const Color(0xFFCBD6F6), const Color(0xFFB5BDCC), face.gloom * .7)!;
  Color get _deep => Color.lerp(const Color(0xFFA9B8E8), const Color(0xFF98A2B5), face.gloom * .7)!;
  Color get _bounce => Color.lerp(const Color(0xFF9CCBFF), const Color(0xFFAEB8C8), face.gloom * .7)!;

  Paint _sphere(Offset c, double r) => Paint()
    ..shader = ui.Gradient.radial(c + Offset(-r * .35, -r * .45), r * 1.5, [_lit, _lit, _mid, _shade], const [0, .25, .65, 1]);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120;
    canvas.save();
    canvas.scale(s);

    // Soft contact shadow that shrinks as Kumo rises.
    final lift = ((-bob).clamp(0.0, 26.0)) / 26;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(60, 104), width: 74 * (1 - lift * .4), height: 9 * (1 - lift * .3)),
      Paint()
        ..color = (dark ? Colors.black : const Color(0xFF1B2A5A)).withValues(alpha: (dark ? .45 : .16) * (1 - lift * .5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
    );

    canvas.save();
    canvas.translate(60 + dx, 94 + bob);
    canvas.rotate(rot);
    canvas.scale(sx, sy);
    canvas.translate(-60, -94);

    // Resting hands tuck behind the cloud; raised hands come out in front.
    if (face.armL < .45) _arm(canvas, left: true, a: face.armL);
    if (face.armR < .45) _arm(canvas, left: false, a: face.armR);
    _bodyPaint(canvas);
    _face(canvas);
    if (face.armL >= .45) _arm(canvas, left: true, a: face.armL);
    if (face.armR >= .45) _arm(canvas, left: false, a: face.armR);
    if (listen > .01) _headphones(canvas, listen);
    if (talk != null) _waves(canvas, talk!);
    canvas.restore();

    if (think != null) _thought(canvas, think!);
    for (final p in parts) {
      _part(canvas, p);
    }
    canvas.restore();
  }

  void _bodyPaint(Canvas canvas) {
    // One volume: bright crown fading to a cool, shaded underside.
    canvas.drawPath(
      _body,
      Paint()..shader = ui.Gradient.linear(const Offset(0, 10), const Offset(0, 93), [_lit, _lit, _mid, _shade], const [0, .35, .72, 1]),
    );
    canvas.save();
    canvas.clipPath(_body);
    // Soft folds under each bump of the crown...
    for (final q in _puffs) {
      canvas.drawCircle(
        Offset(q.x + q.r * .1, q.y + q.r * .6),
        q.r * .85,
        Paint()
          ..color = _shade.withValues(alpha: .5)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, q.r * .32),
      );
    }
    // ...and a pillowy highlight on top of each bump. They fade out, so no
    // hard sphere edges appear.
    for (final q in _puffs) {
      final c = Offset(q.x, q.y);
      canvas.drawCircle(
        c,
        q.r * 1.05,
        Paint()
          ..shader = ui.Gradient.radial(c + Offset(-q.r * .22, -q.r * .32), q.r * 1.05, [
            _lit,
            _lit.withValues(alpha: .85),
            _lit.withValues(alpha: 0),
          ], const [0, .45, 1]),
      );
    }
    // Belly: soft brightening where the face sits.
    canvas.drawOval(
      const Rect.fromLTWH(30, 52, 60, 34),
      Paint()
        ..color = _lit.withValues(alpha: .55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    // Underside: ambient occlusion and a sky-blue bounce light.
    canvas.drawRect(
      const Rect.fromLTWH(0, 72, 120, 24),
      Paint()..shader = ui.Gradient.linear(const Offset(0, 76), const Offset(0, 94), [_deep.withValues(alpha: 0), _deep.withValues(alpha: .5)]),
    );
    canvas.drawPath(
      _body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.8)
        ..shader = ui.Gradient.linear(const Offset(0, 62), const Offset(0, 94), [_bounce.withValues(alpha: 0), _bounce.withValues(alpha: .9)]),
    );
    // Sunlit sheen on the crown.
    canvas.drawOval(
      const Rect.fromLTWH(52, 14, 24, 9),
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );
    canvas.drawOval(
      const Rect.fromLTWH(33, 29, 15, 6),
      Paint()
        ..color = Colors.white.withValues(alpha: .9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    );
    canvas.restore();
    // Fluffy edge: a faint glow and the lightest possible line.
    canvas.drawPath(
      _body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Colors.white.withValues(alpha: dark ? .25 : .5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
    );
    canvas.drawPath(
      _body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7
        ..shader = ui.Gradient.linear(const Offset(0, 10), const Offset(0, 93), [
          (dark ? const Color(0xFF8FA8E6) : outline).withValues(alpha: .15),
          (dark ? const Color(0xFF8FA8E6) : outline).withValues(alpha: .7),
        ]),
    );
  }

  /// Little cloud-tuft hands that stay tucked into the body.
  /// a: -0.4 (hanging) .. 0 (rest) .. 1.3 (raised high).
  void _arm(Canvas canvas, {required bool left, required double a}) {
    final sign = left ? -1.0 : 1.0;
    final anchor = Offset(60 + sign * 34, 78);
    final ang = 1.2 + a * 1.0;
    final c = anchor + Offset(sin(ang) * sign, cos(ang)) * 13;
    const r = 7.6;
    canvas.save();
    canvas.clipPath(_body);
    canvas.drawCircle(
      c + Offset(-sign * 1.5, 2.5),
      r,
      Paint()
        ..color = _deep.withValues(alpha: .45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6),
    );
    canvas.restore();
    // two overlapping puffs make a tuft rather than a ball
    for (final (o, rr) in [(Offset(sign * 3.2, -2.2), r * .72), (Offset.zero, r)]) {
      final cc = c + o;
      canvas.drawCircle(cc, rr, _sphere(cc, rr));
    }
    canvas.drawCircle(
      c + const Offset(-2.4, -3),
      2.4,
      Paint()
        ..color = Colors.white.withValues(alpha: .9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .6
        ..color = (dark ? const Color(0xFF8FA8E6) : outline).withValues(alpha: .5),
    );
  }

  void _face(Canvas canvas) {
    final f = face;
    final gx = f.gazeX * 2.4, gy = f.gazeY * 2.0;
    const ey = 66.0;
    const eyes = [46.0, 74.0];

    // Cheeks: soft blush that fades into the body.
    if (f.cheek > .02) {
      for (final x in [33.0, 87.0]) {
        final c = Offset(x, 76.5);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 17, height: 11),
          Paint()
            ..shader = ui.Gradient.radial(c, 8.5, [
              const Color(0xFFFF8AA8).withValues(alpha: .62 * f.cheek),
              const Color(0xFFFF8AA8).withValues(alpha: 0),
            ]),
        );
      }
    }

    // Brows (worried or surprised)
    if (f.brow > .05 || f.browUp > .05) {
      final bp = Paint()
        ..color = ink.withValues(alpha: max(f.brow, f.browUp).clamp(0.0, 1.0) * .85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (final (i, x) in eyes.indexed) {
        final inner = i == 0 ? 1.0 : -1.0;
        final y = ey - 13 - f.browUp * 3.5;
        final tilt = f.brow * 3;
        final p = Path()
          ..moveTo(x - 4.5 * inner, y + tilt * .3)
          ..quadraticBezierTo(x, y - 1.5 - tilt * .4, x + 4.5 * inner, y - tilt);
        canvas.drawPath(p, bp);
      }
    }

    // Eyes: glossy, with a blue iris glow, two catchlights and a lid shadow.
    final open = (f.eyeOpen * blink).clamp(0.04, 1.4);
    final smile = f.smileEyes.clamp(0.0, 1.0);
    for (final x in eyes) {
      final c = Offset(x + gx, ey + gy + (1 - open) * 1.6);
      if (smile < .98) {
        final a = 1 - smile;
        final w = 11.0 + (f.eyeOpen > 1 ? (f.eyeOpen - 1) * 4 : 0);
        final h = max(1.8, 15.0 * open);
        final r = Rect.fromCenter(center: c, width: w, height: h);
        canvas.drawOval(
          r,
          Paint()
            ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [
              const Color(0xFF141B33).withValues(alpha: a),
              const Color(0xFF1E2A55).withValues(alpha: a),
              const Color(0xFF3D5AB8).withValues(alpha: a),
            ], const [0, .55, 1]),
        );
        if (open > .35) {
          canvas.save();
          canvas.clipPath(Path()..addOval(r));
          // iris glow at the bottom
          canvas.drawOval(
            Rect.fromCenter(center: c + Offset(0, h * .32), width: w * .9, height: h * .55),
            Paint()
              ..color = const Color(0xFF6E8BFF).withValues(alpha: .55 * a)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
          );
          canvas.restore();
          canvas.drawOval(
            Rect.fromCenter(center: c + Offset(w * .17, -h * .2), width: 4.4, height: 5.2 * min(1, open)),
            Paint()..color = Colors.white.withValues(alpha: a),
          );
          canvas.drawCircle(c + Offset(-w * .2, h * .22), 1.25 * min(1, open), Paint()..color = Colors.white.withValues(alpha: .85 * a));
        }
      }
      if (smile > .02) {
        final p = Path()
          ..moveTo(c.dx - 5.5, c.dy + 2.2)
          ..quadraticBezierTo(c.dx, c.dy - 6.5, c.dx + 5.5, c.dy + 2.2);
        canvas.drawPath(
          p,
          Paint()
            ..color = ink.withValues(alpha: smile)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Mouth: one shape covering smile, frown, "o" and an open laugh.
    final w = 6.2 * f.width;
    const my = 79.0;
    final curve = f.curve * 3.8;
    final o = f.open.clamp(0.0, 1.0);
    final mx = 60 + gx * .4;
    if (o < .06) {
      final p = Path()
        ..moveTo(mx - w, my - curve * .3)
        ..quadraticBezierTo(mx, my + curve, mx + w, my - curve * .3);
      canvas.drawPath(
        p,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    } else {
      final upper = my - curve * .25 - o * 1.2;
      final lower = my + curve * .8 + o * 7.5;
      final p = Path()
        ..moveTo(mx - w, upper)
        ..quadraticBezierTo(mx, upper + curve * .45, mx + w, upper)
        ..cubicTo(mx + w * 1.02, lower, mx - w * 1.02, lower, mx - w, upper)
        ..close();
      canvas.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(mx, upper), Offset(mx, lower), [const Color(0xFF2A1630), const Color(0xFF4A2340)]));
      canvas.save();
      canvas.clipPath(p);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(mx + .5, lower - 1), width: w * 1.35, height: 6.5 * o + 2.5),
        Paint()..shader = ui.Gradient.radial(Offset(mx, lower - 2), w, [const Color(0xFFFF8FA6), const Color(0xFFE85A7A)]),
      );
      canvas.restore();
    }
  }

  /// Headphones for listening tasks.
  void _headphones(Canvas canvas, double k) {
    final band = Path()
      ..moveTo(16, 66)
      ..cubicTo(8, -8, 112, -8, 104, 66);
    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(const Offset(0, 6), const Offset(0, 60), [const Color(0xFF5B4BD6).withValues(alpha: k), const Color(0xFF2E2A7A).withValues(alpha: k)]),
    );
    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: .35 * k),
    );
    for (final x in [15.0, 105.0]) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, 68), width: 14, height: 22), const Radius.circular(7));
      canvas.drawRRect(
        r.shift(const Offset(0, 1.5)),
        Paint()
          ..color = const Color(0xFF1B1950).withValues(alpha: .35 * k)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawRRect(r, Paint()..shader = ui.Gradient.linear(r.outerRect.topLeft, r.outerRect.bottomRight, [const Color(0xFF9B87FF).withValues(alpha: k), const Color(0xFF5B43E0).withValues(alpha: k)]));
      canvas.drawRRect(r.deflate(3.4), Paint()..color = const Color(0xFFC4B8FF).withValues(alpha: .7 * k));
      canvas.drawOval(Rect.fromCenter(center: Offset(x - 2, 61), width: 4, height: 6), Paint()..color = Colors.white.withValues(alpha: .6 * k));
    }
  }

  /// Sound waves beside the mouth while speaking.
  void _waves(Canvas canvas, double t) {
    for (var i = 0; i < 3; i++) {
      final ph = ((t * 1.6) + i / 3) % 1;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF2F7BFF).withValues(alpha: (1 - ph) * .9);
      final r = 6 + ph * 14;
      canvas.drawArc(Rect.fromCircle(center: const Offset(96, 66), radius: r), -.6, 1.2, false, paint);
    }
  }

  void _thought(Canvas canvas, double t) {
    final b = Paint()..color = Colors.white;
    final st = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = outline;
    for (final (o, r) in [(const Offset(88, 25), 2.6), (const Offset(93, 17), 3.6)]) {
      canvas.drawCircle(o, r, b);
      canvas.drawCircle(o, r, st);
    }
    final rr = RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(104, 6), width: 30, height: 17), const Radius.circular(9));
    canvas.drawRRect(rr, b);
    canvas.drawRRect(rr, st);
    for (var i = 0; i < 3; i++) {
      final y = sin(t * 6 - i * .9) * 1.6;
      canvas.drawCircle(Offset(96 + i * 8.0, 6 + y), 2, Paint()..color = ink.withValues(alpha: .75));
    }
  }

  void _part(Canvas canvas, _P p) {
    final a = (p.life.clamp(0.0, .45) / .45);
    canvas.save();
    canvas.translate(p.x, p.y);
    canvas.rotate(p.rot);
    canvas.scale(p.size);
    switch (p.kind) {
      case 0: // sparkle
        final path = Path()
          ..moveTo(0, -6)
          ..quadraticBezierTo(1, -1, 6, 0)
          ..quadraticBezierTo(1, 1, 0, 6)
          ..quadraticBezierTo(-1, 1, -6, 0)
          ..quadraticBezierTo(-1, -1, 0, -6);
        canvas.drawPath(path, Paint()..color = const Color(0xFFFFC93C).withValues(alpha: a));
      case 1: // heart
        final path = Path()
          ..moveTo(0, 4)
          ..cubicTo(-7, -1, -4, -8, 0, -4)
          ..cubicTo(4, -8, 7, -1, 0, 4);
        canvas.drawPath(path, Paint()..color = const Color(0xFFFF5C8A).withValues(alpha: a));
      case 2: // music note
        final c = const Color(0xFF7A5CFF).withValues(alpha: a);
        canvas.drawOval(Rect.fromCenter(center: const Offset(-2, 4), width: 6, height: 4.6), Paint()..color = c);
        canvas.drawLine(
          const Offset(.8, 4),
          const Offset(.8, -7),
          Paint()
            ..color = c
            ..strokeWidth = 1.6,
        );
        canvas.drawLine(
          const Offset(.8, -7),
          const Offset(5, -5),
          Paint()
            ..color = c
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
      case 3: // z
        final tp = TextPainter(
          text: TextSpan(
            text: 'z',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF5B7BD5).withValues(alpha: a),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      case 4: // tear
        final path = Path()
          ..moveTo(0, -4)
          ..quadraticBezierTo(3.4, 1, 0, 3.4)
          ..quadraticBezierTo(-3.4, 1, 0, -4);
        canvas.drawPath(path, Paint()..color = const Color(0xFF6CB4FF).withValues(alpha: a));
      case 5: // "!"
        final rr = RRect.fromRectAndRadius(const Rect.fromLTWH(-2.2, -11, 4.4, 11), const Radius.circular(2.2));
        final paint = Paint()..color = const Color(0xFFFF8A00).withValues(alpha: a);
        canvas.drawRRect(rr, paint);
        canvas.drawCircle(const Offset(0, 4.5), 2.4, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KumoPainter o) => true;
}
