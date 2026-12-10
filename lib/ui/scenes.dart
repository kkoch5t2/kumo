import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Original illustrated "photos" for Write About the Photo, drawn in a 320x200 space.
class Scene extends StatelessWidget {
  const Scene(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 16 / 10,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Semantics(label: '練習用のイラスト', child: CustomPaint(painter: _ScenePainter(name))),
        ),
      );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.name);
  final String name;

  Paint f(int c) => Paint()..color = Color(c);

  void person(Canvas c, double x, double y, int shirt, int skin, int hair, {double scale = 1, void Function(Canvas)? extra}) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-9, 0, 18, 26), const Radius.circular(8)), f(shirt));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-7, 22, 5, 16), const Radius.circular(2.5)), f(0xFF3B4A6B));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 22, 5, 16), const Radius.circular(2.5)), f(0xFF3B4A6B));
    c.drawCircle(const Offset(0, -8), 8, f(skin));
    c.drawPath(Path()..moveTo(-8, -9)..arcToPoint(const Offset(8, -9), radius: const Radius.circular(8))..quadraticBezierTo(0, -14, -8, -9), f(hair));
    extra?.call(c);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = max(size.width / 320, size.height / 200);
    canvas.translate((size.width - 320 * s) / 2, (size.height - 200 * s) / 2);
    canvas.scale(s);
    switch (name) {
      case 'park':
        _park(canvas);
      case 'kitchen':
        _kitchen(canvas);
      case 'rain':
        _rain(canvas);
      default:
        _beach(canvas);
    }
  }

  void _park(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8FD0FF), Color(0xFFD9F0FF)]).createShader(const Rect.fromLTWH(0, 0, 320, 200)));
    c.drawCircle(const Offset(270, 38), 20, f(0xFFFFD166));
    c.drawPath(Path()..moveTo(200, 30)..lineTo(214, 44)..lineTo(200, 58)..lineTo(186, 44)..close(), f(0xFFF03E5A));
    c.drawPath(Path()..moveTo(200, 58)..quadraticBezierTo(194, 88, 206, 118), Paint()..color = const Color(0xFF555555)..style = PaintingStyle.stroke);
    c.drawPath(Path()..moveTo(0, 130)..quadraticBezierTo(80, 100, 170, 124)..quadraticBezierTo(260, 148, 320, 116)..lineTo(320, 200)..lineTo(0, 200)..close(), f(0xFF8FD18B));
    c.drawRect(const Rect.fromLTWH(0, 158, 320, 42), f(0xFF69BF6A));
    c.drawRect(const Rect.fromLTWH(40, 92, 10, 60), f(0xFF8A5A3B));
    c.drawCircle(const Offset(45, 84), 28, f(0xFF3F9D58));
    c.drawCircle(const Offset(28, 100), 17, f(0xFF4FB36A));
    c.drawCircle(const Offset(64, 98), 15, f(0xFF4FB36A));
    c.drawRect(const Rect.fromLTWH(292, 100, 8, 50), f(0xFF8A5A3B));
    c.drawCircle(const Offset(296, 92), 22, f(0xFF3F9D58));
    for (final y in [122.0, 138.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(130, y, 90, y == 122 ? 6 : 8), const Radius.circular(3)), f(0xFFB5651D));
    }
    c.drawRect(const Rect.fromLTWH(136, 146, 5, 18), f(0xFF6B3D16));
    c.drawRect(const Rect.fromLTWH(209, 146, 5, 18), f(0xFF6B3D16));
    person(c, 165, 112, 0xFFFF8787, 0xFFF1C27D, 0xFF5C3B1E, extra: (c) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-11, 6, 22, 13), const Radius.circular(2)), f(0xFF1C7ED6));
      c.drawRect(const Rect.fromLTWH(-1, 6, 2, 13), f(0xFFFFFFFF));
    });
    // dog
    c.save();
    c.translate(240, 150);
    const dog = 0xFFC08A5A;
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 32, height: 18), f(dog));
    c.drawCircle(const Offset(14, -8), 8, f(dog));
    c.drawPath(Path()..moveTo(18, -14)..lineTo(22, -21)..lineTo(24, -13)..close(), f(0xFF8A5A3B));
    c.drawCircle(const Offset(17, -9), 1.6, f(0xFF13203A));
    c.drawPath(Path()..moveTo(-16, -2)..quadraticBezierTo(-24, -10, -20, -16), Paint()..color = const Color(dog)..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round);
    c.drawRect(const Rect.fromLTWH(-10, 5, 4, 9), f(dog));
    c.drawRect(const Rect.fromLTWH(6, 5, 4, 9), f(dog));
    c.restore();
  }

  void _kitchen(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFFFF4E0));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(200, 22, 90, 64), const Radius.circular(6)), f(0xFFBFE3FF));
    final frame = Paint()..color = const Color(0xFFE9D3B0)..style = PaintingStyle.stroke..strokeWidth = 6;
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(200, 22, 90, 64), const Radius.circular(6)), frame);
    c.drawLine(const Offset(245, 22), const Offset(245, 86), frame..strokeWidth = 4);
    c.drawLine(const Offset(200, 54), const Offset(290, 54), frame);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(214, 72, 14, 12), const Radius.circular(3)), f(0xFFD9480F));
    c.drawCircle(const Offset(221, 66), 9, f(0xFF40C057));
    c.drawRect(const Rect.fromLTWH(0, 128, 320, 72), f(0xFFC69C6D));
    c.drawRect(const Rect.fromLTWH(0, 122, 320, 10), f(0xFFE9D3B0));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(40, 96, 44, 28), const Radius.circular(6)), f(0xFF495057));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 92, 56, 6), const Radius.circular(3)), f(0xFF343A40));
    final steam = Paint()..color = const Color(0xFFADB5BD)..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
    for (final x in [52.0, 62.0, 72.0]) {
      c.drawPath(Path()..moveTo(x, 84)..quadraticBezierTo(x - 6, 74, x, 66), steam);
    }
    void apron(Canvas c) => c.drawRect(const Rect.fromLTWH(-9, 4, 18, 20), Paint()..color = const Color(0xE6FFFFFF));
    person(c, 110, 86, 0xFF4DABF7, 0xFFE0AC69, 0xFF222222, extra: (c) {
      apron(c);
      c.drawLine(const Offset(9, 8), const Offset(27, 12), Paint()..color = const Color(0xFFE0AC69)..strokeWidth = 5..strokeCap = StrokeCap.round);
      c.drawLine(const Offset(24, 12), const Offset(24, -2), Paint()..color = const Color(0xFF868E96)..strokeWidth = 3);
    });
    person(c, 190, 86, 0xFFF783AC, 0xFF8D5524, 0xFF2B1A10, extra: (c) {
      apron(c);
      c.drawLine(const Offset(9, 10), const Offset(23, 16), Paint()..color = const Color(0xFF8D5524)..strokeWidth = 5..strokeCap = StrokeCap.round);
    });
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(206, 112, 40, 8), const Radius.circular(3)), f(0xFFE9B872));
    c.drawCircle(const Offset(214, 110), 5, f(0xFFF03E5A));
    c.drawCircle(const Offset(226, 109), 5, f(0xFFFAB005));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(232, 104, 10, 7), const Radius.circular(3)), f(0xFF40C057));
  }

  void _rain(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFA5B4C8));
    c.drawRect(const Rect.fromLTWH(10, 40, 70, 130), f(0xFF6C7A91));
    c.drawRect(const Rect.fromLTWH(90, 20, 60, 150), f(0xFF5C6A80));
    c.drawRect(const Rect.fromLTWH(250, 50, 60, 120), f(0xFF6C7A91));
    for (var r = 0; r < 4; r++) {
      for (var col = 0; col < 2; col++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(22.0 + col * 26, 54.0 + r * 28, 14, 14), const Radius.circular(2)), Paint()..color = const Color(0xFFFFE066).withValues(alpha: (r + col) % 3 == 0 ? 1 : .35));
      }
    }
    for (var r = 0; r < 5; r++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(104, 34.0 + r * 26, 32, 12), const Radius.circular(2)), Paint()..color = const Color(0xFFFFE066).withValues(alpha: r.isEven ? 1 : .35));
    }
    c.drawRect(const Rect.fromLTWH(0, 168, 320, 32), f(0xFF495057));
    c.drawRect(const Rect.fromLTWH(0, 164, 320, 6), f(0xFF868E96));
    c.save();
    c.translate(150, 122);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 110, 44), const Radius.circular(10)), f(0xFFFCC419));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 8, 70, 16), const Radius.circular(3)), f(0xFFD0EBFF));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(86, 8, 16, 26), const Radius.circular(3)), f(0xFFD0EBFF));
    c.drawCircle(const Offset(24, 46), 8, f(0xFF212529));
    c.drawCircle(const Offset(88, 46), 8, f(0xFF212529));
    c.restore();
    c.drawRect(const Rect.fromLTWH(48, 96, 4, 70), f(0xFF343A40));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(38, 90, 24, 12), const Radius.circular(3)), f(0xFF1C7ED6));
    void umbrella(Canvas c, double w, int color) {
      c.drawLine(const Offset(0, -14), const Offset(0, -27), Paint()..color = const Color(0xFF333333)..strokeWidth = 2);
      c.drawPath(Path()..moveTo(-w, -26)..arcToPoint(Offset(w, -26), radius: Radius.elliptical(w, w * .66))..close(), f(color));
    }
    person(c, 80, 128, 0xFF37B24D, 0xFFF1C27D, 0xFF5C3B1E, extra: (c) => umbrella(c, 24, 0xFFF03E5A));
    person(c, 118, 130, 0xFF7950F2, 0xFFE0AC69, 0xFF222222, extra: (c) => umbrella(c, 20, 0xFF228BE6));
    final drop = Paint()..color = const Color(0xB3E7F5FF)..strokeWidth = 1.6;
    for (var i = 0; i < 40; i++) {
      final x = (i * 53) % 320.0, y = (i * 37) % 160.0;
      c.drawLine(Offset(x, y), Offset(x - 4, y + 10), drop);
    }
  }

  void _beach(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFD0EBFF));
    c.drawCircle(const Offset(60, 40), 18, f(0xFFFFD43B));
    c.drawRect(const Rect.fromLTWH(0, 80, 320, 60), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1C7ED6), Color(0xFF74C0FC)]).createShader(const Rect.fromLTWH(0, 80, 320, 60)));
    final shore = Path()..moveTo(0, 138);
    for (var x = 0.0; x < 320; x += 80) {
      shore.quadraticBezierTo(x + 40, 130, x + 80, 138);
    }
    c.drawPath(Path.from(shore)..lineTo(320, 200)..lineTo(0, 200)..close(), f(0xFFFFE8A3));
    c.drawPath(shore.shift(const Offset(0, 2)), Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 3);
    c.save();
    c.translate(240, 70);
    c.drawLine(Offset.zero, const Offset(0, 22), Paint()..color = const Color(0xFF495057)..strokeWidth = 2);
    c.drawPath(Path()..moveTo(2, 0)..lineTo(20, 18)..lineTo(2, 18)..close(), f(0xFFFFFFFF));
    c.drawPath(Path()..moveTo(-12, 22)..lineTo(18, 22)..lineTo(12, 30)..lineTo(-6, 30)..close(), f(0xFFE8590C));
    c.restore();
    c.drawLine(const Offset(200, 108), const Offset(202, 172), Paint()..color = const Color(0xFF868E96)..strokeWidth = 3);
    c.drawPath(Path()..moveTo(160, 110)..arcToPoint(const Offset(244, 110), radius: const Radius.elliptical(42, 22))..close(), f(0xFFF03E5A));
    c.drawPath(Path()..moveTo(188, 110)..arcToPoint(const Offset(216, 110), radius: const Radius.elliptical(14, 22))..close(), f(0xFFFFFFFF));
    c.save();
    c.translate(100, 164);
    c.drawRect(const Rect.fromLTWH(-20, -14, 40, 18), f(0xFFE9B872));
    c.drawRect(const Rect.fromLTWH(-14, -28, 12, 16), f(0xFFE9B872));
    c.drawRect(const Rect.fromLTWH(4, -24, 10, 12), f(0xFFE9B872));
    c.drawPath(Path()..moveTo(-8, -28)..lineTo(-8, -38)..lineTo(0, -34)..lineTo(-8, -31), f(0xFFF03E5A));
    c.restore();
    person(c, 140, 140, 0xFFFAB005, 0xFFF1C27D, 0xFFA0522D, scale: .8, extra: (c) => c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(12, 18, 12, 10), const Radius.circular(2)), f(0xFF4DABF7)));
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.name != name;
}
