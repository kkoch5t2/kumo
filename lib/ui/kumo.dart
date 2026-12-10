import 'dart:math';

import 'package:material_ui/material_ui.dart';

enum Mood { calm, happy, joy, wow, sad }

/// Kumo, the cloud mascot. Floats, blinks, and hops when [hop] changes.
class Kumo extends StatefulWidget {
  const Kumo({super.key, this.mood = Mood.happy, this.size = 96, this.hop = 0});
  final Mood mood;
  final double size;
  final int hop;
  @override
  State<Kumo> createState() => _KumoState();
}

class _KumoState extends State<Kumo> with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 4600))..repeat();
  late final AnimationController _hop = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void didUpdateWidget(Kumo old) {
    super.didUpdateWidget(old);
    if (old.hop != widget.hop || (old.mood != widget.mood && widget.mood == Mood.joy)) _hop.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    if (widget.mood == Mood.joy) _hop.forward();
  }

  @override
  void dispose() {
    _float.dispose();
    _blink.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: Listenable.merge([_float, _blink, _hop]),
        builder: (_, _) {
          final f = reduce ? 0.0 : sin(_float.value * 2 * pi) * 4;
          final b = _blink.value;
          final blink = (b > .94 && b < .98) ? .12 : 1.0;
          final h = _hop.value;
          // hop: squash, rise, stretch, land
          final rise = reduce ? 0.0 : -sin(h * pi) * 18;
          final sy = reduce ? 1.0 : 1 + (h < .15 ? -h * 1.2 : h > .85 ? -(1 - h) * 1.2 : sin(h * pi) * .06);
          return SizedBox(
            width: widget.size,
            height: widget.size * .82,
            child: CustomPaint(painter: _KumoPainter(widget.mood, f + rise, blink, sy)),
          );
        },
      ),
    );
  }
}

class _KumoPainter extends CustomPainter {
  _KumoPainter(this.mood, this.dy, this.blink, this.sy);
  final Mood mood;
  final double dy, blink, sy;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108;
    canvas.scale(s);
    // ground shadow shrinks while airborne
    final lift = (-dy).clamp(0, 20) / 20;
    canvas.drawOval(Rect.fromCenter(center: const Offset(54, 84), width: 60 * (1 - lift * .3), height: 8), Paint()..color = const Color(0x1F000000));
    canvas.save();
    canvas.translate(0, dy);
    canvas.translate(54, 74);
    canvas.scale(2 - sy, sy);
    canvas.translate(-54, -74);

    final body = Path()
      ..moveTo(22, 74)
      ..arcToPoint(const Offset(19, 42.4), radius: const Radius.circular(16))
      ..arcToPoint(const Offset(48, 22), radius: const Radius.circular(22))
      ..arcToPoint(const Offset(90, 34), radius: const Radius.circular(24))
      ..arcToPoint(const Offset(88, 74), radius: const Radius.circular(18))
      ..close();
    canvas.drawPath(body, Paint()..color = Colors.white);
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(const Rect.fromLTWH(0, 67, 108, 10), Paint()..color = const Color(0xFFD3E4FF));
    canvas.restore();

    const ink = Color(0xFF13203A);
    final eye = Paint()..color = ink;
    for (final x in [41.0, 67.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x, 52), width: 8.8, height: 12 * blink), eye);
      if (blink > .5) canvas.drawCircle(Offset(x + 1.6, 49.6), 1.6, Paint()..color = Colors.white);
    }
    final cheek = Paint()..color = const Color(0xCCFFADC0);
    canvas.drawOval(Rect.fromCenter(center: const Offset(32, 62), width: 12, height: 7.2), cheek);
    canvas.drawOval(Rect.fromCenter(center: const Offset(76, 62), width: 12, height: 7.2), cheek);

    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    final pink = Paint()..color = const Color(0xFFFF6B81);
    switch (mood) {
      case Mood.happy:
        final p = Path()
          ..moveTo(46, 66)
          ..quadraticBezierTo(54, 74, 62, 66);
        canvas.drawPath(p, pink);
        canvas.drawPath(p, stroke);
      case Mood.joy:
        canvas.drawPath(Path()..moveTo(43, 63)..quadraticBezierTo(54, 78, 65, 63)..close(), Paint()..color = ink);
        canvas.drawPath(Path()..moveTo(48, 70)..quadraticBezierTo(54, 74, 60, 70)..close(), pink);
      case Mood.wow:
        canvas.drawOval(Rect.fromCenter(center: const Offset(54, 68), width: 10, height: 12), Paint()..color = ink);
      case Mood.sad:
        canvas.drawPath(Path()..moveTo(47, 70)..quadraticBezierTo(54, 64, 61, 70), stroke);
      case Mood.calm:
        canvas.drawPath(Path()..moveTo(48, 66)..quadraticBezierTo(54, 71, 60, 66), stroke);
    }
    canvas.restore();

    if (mood == Mood.sad) {
      canvas.drawPath(Path()..moveTo(84, 40 + dy)..quadraticBezierTo(88, 47 + dy, 84, 50 + dy)..quadraticBezierTo(80, 47 + dy, 84, 40 + dy), Paint()..color = const Color(0xFF74C0FC));
    }
    if (mood == Mood.joy) {
      final sp = Paint()
        ..color = const Color(0xFFFFD166)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(10, 30 + dy), Offset(14, 34 + dy), sp);
      canvas.drawLine(Offset(98, 26 + dy), Offset(94, 31 + dy), sp);
      canvas.drawLine(Offset(104, 52 + dy), Offset(98, 52 + dy), sp);
    }
  }

  @override
  bool shouldRepaint(_KumoPainter o) => o.mood != mood || o.dy != dy || o.blink != blink || o.sy != sy;
}
