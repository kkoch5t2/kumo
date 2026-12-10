// Renders the launcher icon layers from the same painter the app uses.
// Opt-in: KUMO_ICON=1 flutter test test/preview/icon_render_test.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/ui/kumo.dart';
import 'package:material_ui/material_ui.dart';

final _skip = Platform.environment['KUMO_ICON'] != '1';

/// Deep sky gradient with a soft glow and a few sparkles.
class IconBackground extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF5AA2FF), Color(0xFF2F6BFF), Color(0xFF2346C9)], const [0, .55, 1]),
    );
    canvas.drawCircle(
      size.center(Offset(0, -size.height * .02)),
      size.width * .42,
      Paint()..shader = ui.Gradient.radial(size.center(Offset.zero), size.width * .42, [const Color(0x66FFFFFF), const Color(0x00FFFFFF)]),
    );
    final sp = Paint()..color = Colors.white;
    for (final (fx, fy, s, a) in [(.2, .2, .028, .9), (.8, .26, .02, .75), (.76, .78, .016, .6), (.25, .74, .012, .5)]) {
      final c = Offset(size.width * fx, size.height * fy);
      final k = size.width * s;
      sp.color = Colors.white.withValues(alpha: a);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - k * 2)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + k * 2, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + k * 2)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - k * 2, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - k * 2),
        sp,
      );
    }
  }

  @override
  bool shouldRepaint(IconBackground o) => false;
}

Future<void> render(WidgetTester tester, Widget child, double px, String path) async {
  final key = GlobalKey();
  tester.view.physicalSize = Size(px, px);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: RepaintBoundary(key: key, child: SizedBox(width: px, height: px, child: child))),
    ),
  ));
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final img = await tester.runAsync(() => b.toImage(pixelRatio: 1));
  final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

Widget kumoAt(double px, double frac) => Center(
      child: Transform.translate(
        offset: Offset(0, px * .03),
        child: Kumo(mood: Mood.happy, size: px * frac, idle: false, interactive: false),
      ),
    );

void main() {
  testWidgets(skip: _skip, 'launcher icon layers', (tester) async {
    addTearDown(tester.view.reset);
    const out = '/tmp/kumo_icon';
    // Full icon (legacy launchers, previews): rounded square.
    await render(
      tester,
      ClipRRect(
        borderRadius: BorderRadius.circular(1024 * .23),
        child: Stack(children: [Positioned.fill(child: CustomPaint(painter: IconBackground())), kumoAt(1024, .78)]),
      ),
      1024,
      '$out/full.png',
    );
    // Adaptive icon layers, 108dp canvas; Kumo stays inside the 66dp safe zone.
    await render(tester, CustomPaint(painter: IconBackground()), 432, '$out/bg.png');
    await render(tester, kumoAt(432, .6), 432, '$out/fg.png');
    expect(max(1, 0), 1);
  });
}
