import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen particle layer for confetti and bursts. Call [Fx.burst] / [Fx.confetti] from anywhere.
class Fx extends StatefulWidget {
  const Fx({super.key, required this.child});
  final Widget child;

  static final _key = GlobalKey<_FxState>();
  static Widget wrap(Widget child) => Fx(key: _key, child: child);

  static void burst(Offset at, {int count = 24, double spread = 1}) => _key.currentState?._burst(at, count, spread);
  static void confetti() {
    final s = _key.currentState;
    if (s == null) return;
    final size = s.context.size ?? const Size(400, 800);
    for (var i = 0; i < 5; i++) {
      Future.delayed(Duration(milliseconds: i * 180), () => s._burst(Offset(size.width * (.15 + s._r.nextDouble() * .7), size.height * .32), 40, 1.6));
    }
  }

  @override
  State<Fx> createState() => _FxState();
}

class _P {
  _P(this.x, this.y, this.vx, this.vy, this.r, this.c, this.life, this.rot, this.square);
  double x, y, vx, vy, r, life, rot;
  final Color c;
  final bool square;
}

class _FxState extends State<Fx> with SingleTickerProviderStateMixin {
  final _r = Random();
  final _parts = <_P>[];
  late final Ticker _ticker = createTicker(_tick);
  static const _colors = [Color(0xFF2F7BFF), Color(0xFFFF9F1C), Color(0xFF12B886), Color(0xFFFF6B81), Color(0xFFFFD43B), Color(0xFF7A5CFF)];

  void _burst(Offset at, int n, double spread) {
    if (!mounted || MediaQuery.of(context).disableAnimations) return;
    for (var i = 0; i < n; i++) {
      final a = _r.nextDouble() * pi * 2, v = spread * (3 + _r.nextDouble() * 7);
      _parts.add(_P(at.dx, at.dy, cos(a) * v, sin(a) * v - (spread > 1 ? 6 : 3), 3 + _r.nextDouble() * 5, _colors[i % _colors.length], 60 + _r.nextDouble() * 50, _r.nextDouble() * 6, _r.nextBool()));
    }
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration _) {
    for (final p in _parts) {
      p.vy += .25;
      p.vx *= .99;
      p.x += p.vx;
      p.y += p.vy;
      p.rot += .2;
      p.life--;
    }
    _parts.removeWhere((p) => p.life <= 0);
    if (_parts.isEmpty) _ticker.stop();
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        widget.child,
        if (_parts.isNotEmpty) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _FxPainter(_parts)))),
      ]);
}

class _FxPainter extends CustomPainter {
  _FxPainter(this.parts);
  final List<_P> parts;
  @override
  void paint(Canvas canvas, Size size) {
    for (final p in parts) {
      final paint = Paint()..color = p.c.withValues(alpha: min(1.0, p.life / 30));
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rot);
      if (p.square) {
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.r * 2, height: p.r), paint);
      } else {
        canvas.drawCircle(Offset.zero, p.r / 1.3, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FxPainter old) => true;
}

/// "+12 XP" that floats up and fades.
class FloatUp extends StatelessWidget {
  const FloatUp({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOut,
        builder: (_, t, child) => Opacity(opacity: 1 - t, child: Transform.translate(offset: Offset(0, -60 * t), child: child)),
        child: Text(text, style: const TextStyle(color: Color(0xFFFF9F1C), fontWeight: FontWeight.w900, fontSize: 22)),
      );
}

/// Horizontal shake used on wrong answers.
class Shake extends StatelessWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        key: ValueKey(trigger),
        tween: Tween(begin: trigger == 0 ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 420),
        builder: (_, t, c) => Transform.translate(offset: Offset(sin(t * pi * 4) * 8 * (1 - t), 0), child: c),
        child: child,
      );
}
