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
      case 'cafe':
        _cafe(canvas);
      case 'snow':
        _snow(canvas);
      case 'library':
        _library(canvas);
      case 'market':
        _market(canvas);
      case 'station':
        _station(canvas);
      case 'classroom':
        _classroom(canvas);
      case 'camping':
        _camping(canvas);
      case 'office':
        _office(canvas);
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

  void _cafe(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFF8E9D6));
    // big window with a street view
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 18, 150, 92), const Radius.circular(6)), f(0xFFBFE3FF));
    c.drawRect(const Rect.fromLTWH(30, 60, 30, 50), f(0xFFE9A6A6));
    c.drawRect(const Rect.fromLTWH(66, 46, 36, 64), f(0xFFB2C7E8));
    c.drawRect(const Rect.fromLTWH(108, 66, 52, 44), f(0xFFF2D18B));
    final frame = Paint()..color = const Color(0xFF8A5A3B)..style = PaintingStyle.stroke..strokeWidth = 5;
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 18, 150, 92), const Radius.circular(6)), frame);
    c.drawLine(const Offset(95, 18), const Offset(95, 110), frame..strokeWidth = 3);
    // menu board
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(206, 22, 84, 56), const Radius.circular(4)), f(0xFF2F3B33));
    final chalk = Paint()..color = const Color(0xCCFFFFFF)..strokeWidth = 2..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(216, 34.0 + i * 11), Offset(258.0 - (i % 2) * 14, 34.0 + i * 11), chalk);
      c.drawLine(Offset(270, 34.0 + i * 11), Offset(280, 34.0 + i * 11), chalk);
    }
    // counter and floor
    c.drawRect(const Rect.fromLTWH(0, 150, 320, 50), f(0xFFC69C6D));
    // barista behind the counter
    person(c, 236, 66, 0xFF2F9E44, 0xFFE0AC69, 0xFF222222, extra: (c) => c.drawRect(const Rect.fromLTWH(-9, 4, 18, 20), Paint()..color = const Color(0xE6FFFFFF)));
    c.drawRect(const Rect.fromLTWH(196, 96, 124, 56), f(0xFF8A5A3B));
    c.drawRect(const Rect.fromLTWH(196, 92, 124, 8), f(0xFFB5651D));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(270, 70, 22, 22), const Radius.circular(4)), f(0xFF495057));
    // table with two friends
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(70, 130, 80, 7), const Radius.circular(3)), f(0xFFFFFFFF));
    c.drawRect(const Rect.fromLTWH(107, 136, 6, 30), f(0xFF868E96));
    person(c, 62, 104, 0xFFFF8787, 0xFFF1C27D, 0xFF5C3B1E, extra: (c) => c.drawLine(const Offset(9, 8), const Offset(22, 22), Paint()..color = const Color(0xFFF1C27D)..strokeWidth = 5..strokeCap = StrokeCap.round));
    person(c, 158, 104, 0xFF4DABF7, 0xFF8D5524, 0xFF2B1A10, extra: (c) => c.drawLine(const Offset(-9, 8), const Offset(-22, 22), Paint()..color = const Color(0xFF8D5524)..strokeWidth = 5..strokeCap = StrokeCap.round));
    for (final x in [92.0, 124.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 120, 12, 10), const Radius.circular(2)), f(0xFFFFFFFF));
      c.drawPath(Path()..moveTo(x + 4, 116)..quadraticBezierTo(x + 1, 110, x + 5, 104), Paint()..color = const Color(0xFFADB5BD)..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round);
    }
    c.drawCircle(const Offset(110, 125), 5, f(0xFFE9B872));
  }

  void _snow(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB9D7F0), Color(0xFFEAF4FB)]).createShader(const Rect.fromLTWH(0, 0, 320, 200)));
    // mountains
    c.drawPath(Path()..moveTo(0, 110)..lineTo(70, 40)..lineTo(140, 110)..close(), f(0xFF9AB3CC));
    c.drawPath(Path()..moveTo(90, 110)..lineTo(190, 26)..lineTo(290, 110)..close(), f(0xFF8AA4BF));
    c.drawPath(Path()..moveTo(170, 43)..lineTo(190, 26)..lineTo(210, 43)..lineTo(198, 40)..lineTo(190, 46)..lineTo(182, 40)..close(), f(0xFFFFFFFF));
    c.drawPath(Path()..moveTo(0, 120)..quadraticBezierTo(160, 92, 320, 122)..lineTo(320, 200)..lineTo(0, 200)..close(), f(0xFFFFFFFF));
    // pine trees
    for (final (x, s) in [(30.0, 1.0), (280.0, 1.2), (300.0, .8)]) {
      c.save();
      c.translate(x, 128);
      c.scale(s);
      c.drawRect(const Rect.fromLTWH(-3, 0, 6, 12), f(0xFF8A5A3B));
      c.drawPath(Path()..moveTo(-16, 2)..lineTo(0, -34)..lineTo(16, 2)..close(), f(0xFF2B8A3E));
      c.drawPath(Path()..moveTo(-8, -18)..lineTo(0, -34)..lineTo(8, -18)..close(), f(0xFFFFFFFF));
      c.restore();
    }
    // snowman
    c.drawCircle(const Offset(110, 156), 22, f(0xFFFFFFFF));
    c.drawCircle(const Offset(110, 124), 15, f(0xFFFFFFFF));
    final ring = Paint()..color = const Color(0xFFD0DCE8)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    c.drawCircle(const Offset(110, 156), 22, ring);
    c.drawCircle(const Offset(110, 124), 15, ring);
    c.drawCircle(const Offset(105, 121), 1.8, f(0xFF212529));
    c.drawCircle(const Offset(115, 121), 1.8, f(0xFF212529));
    c.drawPath(Path()..moveTo(110, 125)..lineTo(122, 128)..lineTo(110, 128)..close(), f(0xFFF76707));
    c.drawRect(const Rect.fromLTWH(98, 135, 24, 5), f(0xFFE03131));
    c.drawRect(const Rect.fromLTWH(100, 100, 20, 10), f(0xFF343A40));
    c.drawRect(const Rect.fromLTWH(96, 109, 28, 3), f(0xFF343A40));
    // two children, one throwing a snowball
    person(c, 170, 136, 0xFF1C7ED6, 0xFFF1C27D, 0xFFE03131, extra: (c) {
      c.drawLine(const Offset(9, 6), const Offset(20, -6), Paint()..color = const Color(0xFF1C7ED6)..strokeWidth = 5..strokeCap = StrokeCap.round);
      c.drawCircle(const Offset(22, -9), 4, f(0xFFFFFFFF));
    });
    person(c, 226, 140, 0xFFF59F00, 0xFF8D5524, 0xFF2B8A3E, scale: .9);
    // a sled
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(240, 170, 40, 7), const Radius.circular(3)), f(0xFFC92A2A));
    c.drawPath(Path()..moveTo(236, 180)..lineTo(284, 180)..quadraticBezierTo(292, 180, 290, 172), Paint()..color = const Color(0xFF495057)..style = PaintingStyle.stroke..strokeWidth = 2);
    final flake = Paint()..color = Colors.white;
    for (var i = 0; i < 36; i++) {
      c.drawCircle(Offset((i * 47) % 320.0, (i * 29) % 110.0), 1.4 + (i % 3) * .6, flake);
    }
  }

  void _library(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFEDE3D1));
    // shelves
    const colors = [0xFFC92A2A, 0xFF1C7ED6, 0xFF2B8A3E, 0xFFF59F00, 0xFF7048E8, 0xFF495057, 0xFFE8590C];
    for (final sx in [12.0, 214.0]) {
      c.drawRect(Rect.fromLTWH(sx, 12, 94, 140), f(0xFF8A5A3B));
      for (var r = 0; r < 4; r++) {
        final y = 18.0 + r * 34;
        c.drawRect(Rect.fromLTWH(sx + 5, y, 84, 28), f(0xFF6B3D16));
        var x = sx + 7;
        var i = r * 3 + (sx > 100 ? 2 : 0);
        while (x < sx + 84) {
          final w = 6.0 + (i * 7) % 5;
          final h = 20.0 + (i * 5) % 7;
          c.drawRect(Rect.fromLTWH(x, y + 28 - h, w, h), f(colors[i % colors.length]));
          x += w + 1.5;
          i++;
        }
      }
    }
    // window and lamp
    final arch = RRect.fromRectAndCorners(const Rect.fromLTWH(130, 16, 60, 60), topLeft: const Radius.circular(30), topRight: const Radius.circular(30));
    c.drawRRect(arch, f(0xFFBFE3FF));
    c.drawLine(const Offset(160, 16), const Offset(160, 76), Paint()..color = const Color(0xFFB5651D)..strokeWidth = 3);
    c.drawRRect(arch, Paint()..color = const Color(0xFFB5651D)..style = PaintingStyle.stroke..strokeWidth = 4);
    c.drawRect(const Rect.fromLTWH(0, 152, 320, 48), f(0xFFB08560));
    // reading table
    c.drawRect(const Rect.fromLTWH(96, 122, 128, 8), f(0xFF8A5A3B));
    c.drawRect(const Rect.fromLTWH(104, 130, 6, 34), f(0xFF6B3D16));
    c.drawRect(const Rect.fromLTWH(210, 130, 6, 34), f(0xFF6B3D16));
    c.drawLine(const Offset(200, 122), const Offset(200, 96), Paint()..color = const Color(0xFF343A40)..strokeWidth = 2);
    c.drawPath(Path()..moveTo(190, 98)..lineTo(210, 98)..lineTo(204, 88)..lineTo(196, 88)..close(), f(0xFF2B8A3E));
    c.drawCircle(const Offset(200, 100), 14, Paint()..color = const Color(0x55FFE066));
    // a student writing notes, another carrying books
    person(c, 140, 90, 0xFF7048E8, 0xFFF1C27D, 0xFF222222, extra: (c) {
      c.drawLine(const Offset(9, 10), const Offset(20, 30), Paint()..color = const Color(0xFFF1C27D)..strokeWidth = 5..strokeCap = StrokeCap.round);
    });
    c.drawRect(const Rect.fromLTWH(150, 116, 26, 6), f(0xFFFFFFFF));
    c.drawRect(const Rect.fromLTWH(120, 114, 18, 8), f(0xFFC92A2A));
    person(c, 262, 118, 0xFFE64980, 0xFF8D5524, 0xFF2B1A10, extra: (c) {
      c.drawRect(const Rect.fromLTWH(-12, 4, 24, 6), f(0xFF1C7ED6));
      c.drawRect(const Rect.fromLTWH(-11, -2, 22, 6), f(0xFFF59F00));
      c.drawRect(const Rect.fromLTWH(-13, 10, 26, 6), f(0xFF2B8A3E));
    });
  }

  void _market(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFCFE8FF));
    c.drawCircle(const Offset(290, 30), 16, f(0xFFFFD43B));
    c.drawRect(const Rect.fromLTWH(0, 150, 320, 50), f(0xFFD9C7A8));
    // two stalls with striped awnings
    void stall(double x, int a, int b, List<int> produce) {
      for (var i = 0; i < 6; i++) {
        c.drawRect(Rect.fromLTWH(x + i * 20, 40, 20, 22), f(i.isEven ? a : b));
      }
      final scallop = Path()..moveTo(x, 62);
      for (var i = 0; i < 6; i++) {
        scallop.arcToPoint(Offset(x + i * 20 + 20, 62), radius: const Radius.circular(10), clockwise: false);
      }
      c.drawPath(scallop..close(), f(a));
      c.drawRect(Rect.fromLTWH(x + 4, 62, 4, 60), f(0xFF8A5A3B));
      c.drawRect(Rect.fromLTWH(x + 112, 62, 4, 60), f(0xFF8A5A3B));
      c.drawRect(Rect.fromLTWH(x - 2, 112, 124, 34), f(0xFFB5651D));
      for (var i = 0; i < produce.length; i++) {
        final cx = x + 16 + i * 30.0;
        c.drawOval(Rect.fromCenter(center: Offset(cx, 112), width: 26, height: 10), f(0xFFE9D3B0));
        for (var k = 0; k < 4; k++) {
          c.drawCircle(Offset(cx - 7 + k * 4.5, 106 - (k % 2) * 3), 4.2, f(produce[i]));
        }
      }
    }
    stall(18, 0xFFF03E5A, 0xFFFFFFFF, [0xFFE03131, 0xFFF59F00, 0xFF40C057, 0xFF7048E8]);
    stall(180, 0xFF1C7ED6, 0xFFFFFFFF, [0xFFFAB005, 0xFF2B8A3E, 0xFFE8590C, 0xFFC2255C]);
    // vendor, a shopper with a basket, and a child
    person(c, 80, 74, 0xFF2B8A3E, 0xFFE0AC69, 0xFF222222, scale: .9);
    person(c, 160, 128, 0xFFFF922B, 0xFFF1C27D, 0xFF5C3B1E, extra: (c) {
      c.drawLine(const Offset(9, 8), const Offset(16, 20), Paint()..color = const Color(0xFFF1C27D)..strokeWidth = 5..strokeCap = StrokeCap.round);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(10, 18, 18, 12), const Radius.circular(3)), f(0xFFC69C6D));
      c.drawCircle(const Offset(15, 17), 3, f(0xFFE03131));
      c.drawCircle(const Offset(22, 17), 3, f(0xFF40C057));
    });
    person(c, 138, 146, 0xFF4DABF7, 0xFFF1C27D, 0xFF5C3B1E, scale: .6);
    person(c, 250, 74, 0xFFF783AC, 0xFF8D5524, 0xFF2B1A10, scale: .9);
  }

  void _station(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFDCE7F2));
    // roof and pillars
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 22), f(0xFF5C6A80));
    for (final x in [20.0, 160.0, 300.0]) {
      c.drawRect(Rect.fromLTWH(x - 4, 22, 8, 108), f(0xFF6C7A91));
    }
    // clock
    c.drawLine(const Offset(160, 22), const Offset(160, 34), Paint()..color = const Color(0xFF343A40)..strokeWidth = 2);
    c.drawCircle(const Offset(160, 46), 13, f(0xFFFFFFFF));
    c.drawCircle(const Offset(160, 46), 13, Paint()..color = const Color(0xFF343A40)..style = PaintingStyle.stroke..strokeWidth = 2.5);
    final hand = Paint()..color = const Color(0xFF343A40)..strokeWidth = 2..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(160, 46), const Offset(160, 37), hand);
    c.drawLine(const Offset(160, 46), const Offset(167, 49), hand);
    // train on the left
    c.save();
    c.translate(-10, 58);
    c.drawRRect(RRect.fromRectAndCorners(const Rect.fromLTWH(0, 0, 150, 66), topRight: const Radius.circular(26), bottomRight: const Radius.circular(6)), f(0xFF2F9E44));
    c.drawRect(const Rect.fromLTWH(0, 44, 150, 8), f(0xFFFCC419));
    for (var i = 0; i < 4; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(14.0 + i * 30, 10, 22, 22), const Radius.circular(4)), f(0xFFD0EBFF));
    }
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(128, 12, 14, 22), const Radius.circular(5)), f(0xFFD0EBFF));
    c.restore();
    // platform
    c.drawRect(const Rect.fromLTWH(0, 128, 320, 72), f(0xFFADB5BD));
    c.drawRect(const Rect.fromLTWH(0, 128, 320, 6), f(0xFFFCC419));
    // bench and sign
    c.drawRect(const Rect.fromLTWH(232, 140, 54, 6), f(0xFF8A5A3B));
    c.drawRect(const Rect.fromLTWH(236, 146, 4, 14), f(0xFF495057));
    c.drawRect(const Rect.fromLTWH(278, 146, 4, 14), f(0xFF495057));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(222, 70, 66, 20), const Radius.circular(4)), f(0xFF1C7ED6));
    c.drawLine(const Offset(232, 80), const Offset(276, 80), Paint()..color = const Color(0xCCFFFFFF)..strokeWidth = 3..strokeCap = StrokeCap.round);
    c.drawLine(const Offset(255, 90), const Offset(255, 128), Paint()..color = const Color(0xFF495057)..strokeWidth = 3);
    // two travelers with bags walking to the train
    person(c, 170, 112, 0xFFE8590C, 0xFFF1C27D, 0xFF5C3B1E, extra: (c) => c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(9, 16, 14, 16), const Radius.circular(3)), f(0xFF7048E8)));
    person(c, 200, 114, 0xFF1C7ED6, 0xFF8D5524, 0xFF2B1A10, extra: (c) => c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-16, 6, 10, 14), const Radius.circular(3)), f(0xFF495057)));
  }

  void _classroom(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFFFF4E0));
    // board with a map
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(60, 16, 170, 80), const Radius.circular(4)), f(0xFF2F3B33));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(84, 26, 120, 60), const Radius.circular(3)), f(0xFFBFE3FF));
    c.drawPath(Path()..moveTo(96, 50)..quadraticBezierTo(110, 34, 128, 44)..quadraticBezierTo(136, 62, 118, 72)..quadraticBezierTo(98, 70, 96, 50), f(0xFF8FD18B));
    c.drawPath(Path()..moveTo(150, 40)..quadraticBezierTo(176, 32, 190, 48)..quadraticBezierTo(184, 70, 162, 74)..quadraticBezierTo(146, 60, 150, 40), f(0xFF8FD18B));
    c.drawRect(const Rect.fromLTWH(60, 96, 170, 4), f(0xFF8A5A3B));
    // window
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(254, 20, 52, 64), const Radius.circular(4)), f(0xFFBFE3FF));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(254, 20, 52, 64), const Radius.circular(4)), Paint()..color = const Color(0xFFE9D3B0)..style = PaintingStyle.stroke..strokeWidth = 4);
    c.drawRect(const Rect.fromLTWH(0, 150, 320, 50), f(0xFFC69C6D));
    // teacher pointing at the board, desk with a globe
    person(c, 36, 92, 0xFF7048E8, 0xFFE0AC69, 0xFF222222, extra: (c) => c.drawLine(const Offset(9, 6), const Offset(30, -12), Paint()..color = const Color(0xFFE0AC69)..strokeWidth = 4..strokeCap = StrokeCap.round));
    c.drawRect(const Rect.fromLTWH(14, 128, 56, 8), f(0xFF8A5A3B));
    c.drawRect(const Rect.fromLTWH(18, 136, 6, 18), f(0xFF6B3D16));
    c.drawRect(const Rect.fromLTWH(60, 136, 6, 18), f(0xFF6B3D16));
    c.drawRect(const Rect.fromLTWH(50, 120, 3, 8), f(0xFF495057));
    c.drawCircle(const Offset(51, 112), 9, f(0xFF4DABF7));
    c.drawPath(Path()..moveTo(46, 108)..quadraticBezierTo(52, 104, 56, 110)..quadraticBezierTo(52, 116, 46, 108), f(0xFF40C057));
    // three students at desks, one raising a hand
    for (final (x, shirt, skin, hair, raise) in [
      (130.0, 0xFFFF8787, 0xFFF1C27D, 0xFF5C3B1E, false),
      (190.0, 0xFF2F9E44, 0xFF8D5524, 0xFF2B1A10, true),
      (250.0, 0xFFFAB005, 0xFFF1C27D, 0xFFA0522D, false),
    ]) {
      person(c, x, 124, shirt, skin, hair, scale: .9, extra: raise ? (c) => c.drawLine(const Offset(7, 4), const Offset(12, -22), Paint()..color = Color(skin)..strokeWidth = 4.5..strokeCap = StrokeCap.round) : null);
      c.drawRect(Rect.fromLTWH(x - 22, 140, 44, 7), f(0xFFE9B872));
      c.drawRect(Rect.fromLTWH(x - 18, 147, 4, 14), f(0xFF8A5A3B));
      c.drawRect(Rect.fromLTWH(x + 14, 147, 4, 14), f(0xFF8A5A3B));
      c.drawRect(Rect.fromLTWH(x - 8, 136, 16, 4), f(0xFFFFFFFF));
    }
  }

  void _camping(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1B2A5A), Color(0xFF3B4A7B)]).createShader(const Rect.fromLTWH(0, 0, 320, 200)));
    final star = Paint()..color = const Color(0xE6FFFFFF);
    for (var i = 0; i < 40; i++) {
      c.drawCircle(Offset((i * 61) % 320.0, (i * 23) % 100.0), .9 + (i % 3) * .5, star);
    }
    c.drawCircle(const Offset(262, 34), 15, f(0xFFFFF3BF));
    c.drawCircle(const Offset(268, 30), 13, f(0xFF22325F));
    // trees
    for (final x in [24.0, 56.0, 296.0]) {
      c.drawPath(Path()..moveTo(x - 20, 140)..lineTo(x, 70)..lineTo(x + 20, 140)..close(), f(0xFF1E3A2B));
    }
    c.drawRect(const Rect.fromLTWH(0, 138, 320, 62), f(0xFF2B4A35));
    // tent
    c.drawPath(Path()..moveTo(80, 148)..lineTo(130, 86)..lineTo(180, 148)..close(), f(0xFFE8590C));
    c.drawPath(Path()..moveTo(120, 148)..lineTo(130, 112)..lineTo(140, 148)..close(), f(0xFF7A2E00));
    // fire glow and flames
    c.drawCircle(const Offset(224, 150), 44, Paint()..color = const Color(0x40FFA94D));
    for (final a in [-.5, 0.0, .5]) {
      c.save();
      c.translate(224, 160);
      c.rotate(a);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -3, 32, 6), const Radius.circular(3)), f(0xFF8A5A3B));
      c.restore();
    }
    c.drawPath(Path()..moveTo(212, 158)..quadraticBezierTo(214, 136, 224, 126)..quadraticBezierTo(234, 138, 236, 158)..close(), f(0xFFFF922B));
    c.drawPath(Path()..moveTo(218, 158)..quadraticBezierTo(220, 144, 224, 138)..quadraticBezierTo(230, 146, 230, 158)..close(), f(0xFFFFE066));
    // two campers, one roasting something on a stick
    person(c, 190, 140, 0xFF4DABF7, 0xFFF1C27D, 0xFF5C3B1E, scale: .85, extra: (c) {
      c.drawLine(const Offset(8, 8), const Offset(40, -4), Paint()..color = const Color(0xFF8A5A3B)..strokeWidth = 2);
      c.drawCircle(const Offset(41, -5), 3.5, f(0xFFFFFFFF));
    });
    person(c, 262, 140, 0xFFF783AC, 0xFF8D5524, 0xFF2B1A10, scale: .85);
  }

  void _office(Canvas c) {
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 200), f(0xFFF1F3F5));
    // windows with city view
    c.drawRect(const Rect.fromLTWH(0, 0, 320, 70), f(0xFFBFE3FF));
    for (final (x, w, h) in [(10.0, 30.0, 40.0), (46.0, 24.0, 52.0), (240.0, 34.0, 46.0), (280.0, 30.0, 34.0)]) {
      c.drawRect(Rect.fromLTWH(x, 70 - h, w, h), f(0xFFA5B4C8));
    }
    for (final x in [80.0, 160.0, 240.0]) {
      c.drawRect(Rect.fromLTWH(x - 2, 0, 4, 70), f(0xFFDEE2E6));
    }
    // screen with a bar chart
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(96, 18, 128, 76), const Radius.circular(6)), f(0xFF343A40));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(102, 24, 116, 64), const Radius.circular(3)), f(0xFFFFFFFF));
    const bars = [24.0, 36.0, 30.0, 48.0];
    const colors = [0xFF4DABF7, 0xFF51CF66, 0xFFFAB005, 0xFFF03E5A];
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(114.0 + i * 25, 82 - bars[i], 16, bars[i]), f(colors[i]));
    }
    c.drawRect(const Rect.fromLTWH(0, 150, 320, 50), f(0xFFCED4DA));
    // coworkers on each side of the table
    person(c, 70, 104, 0xFF1C7ED6, 0xFFF1C27D, 0xFF222222, extra: (c) => c.drawLine(const Offset(9, 6), const Offset(26, -6), Paint()..color = const Color(0xFFF1C27D)..strokeWidth = 4..strokeCap = StrokeCap.round));
    person(c, 252, 104, 0xFFE64980, 0xFF8D5524, 0xFF2B1A10, extra: (c) {
      c.drawLine(const Offset(-9, 8), const Offset(-18, 18), Paint()..color = const Color(0xFF8D5524)..strokeWidth = 4..strokeCap = StrokeCap.round);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-24, 14, 9, 11), const Radius.circular(2)), f(0xFFFFFFFF));
    });
    // long table with a laptop and a plant
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(40, 136, 240, 9), const Radius.circular(3)), f(0xFF8A5A3B));
    c.drawRect(const Rect.fromLTWH(56, 145, 6, 24), f(0xFF6B3D16));
    c.drawRect(const Rect.fromLTWH(258, 145, 6, 24), f(0xFF6B3D16));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(140, 118, 34, 18), const Radius.circular(2)), f(0xFFADB5BD));
    c.drawRect(const Rect.fromLTWH(136, 134, 42, 3), f(0xFF868E96));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(200, 124, 14, 12), const Radius.circular(3)), f(0xFFD9480F));
    c.drawCircle(const Offset(207, 116), 9, f(0xFF40C057));
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.name != name;
}
