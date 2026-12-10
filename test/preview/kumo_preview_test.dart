// Renders preview sheets to /tmp/kumo_preview for visual review. Not a golden test.
@Tags(['preview'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/ui/kumo.dart';
import 'package:kumo/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> loadFonts() async {
  final l = FontLoader('MPLUSRounded1c');
  for (final w in [500, 700, 800]) {
    l.addFont(rootBundle.load('assets/fonts/MPLUSRounded1c-$w.ttf'));
  }
  await l.load();
  final m = FontLoader('MaterialIcons');
  m.addFont(Future.value(ByteData.sublistView(File('${Platform.environment['FLUTTER_ROOT'] ?? '/home/claude/sdk/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync())));
  await m.load();
}

Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
  final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final img = await tester.runAsync(() => boundary.toImage(pixelRatio: 2));
  final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
  Directory('/tmp/kumo_preview').createSync(recursive: true);
  File('/tmp/kumo_preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

/// Preview renders are opt-in: KUMO_PREVIEW=1 flutter test test/preview
final _skip = Platform.environment['KUMO_PREVIEW'] != '1';

void main() {
  testWidgets(skip: _skip, 'kumo moods sheet', (tester) async {
    await loadFonts();
    tester.view.physicalSize = const Size(1000, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      theme: kumoTheme(Brightness.light),
      home: Material(child: RepaintBoundary(
        key: key,
        child: Container(
          color: const Color(0xFFEEF4FF),
          padding: const EdgeInsets.all(16),
          child: Wrap(spacing: 16, runSpacing: 8, children: [
            for (final m in Mood.values)
              Column(mainAxisSize: MainAxisSize.min, children: [
                Kumo(mood: m, size: 170, idle: false),
                Text(m.name, style: const TextStyle(fontFamily: 'MPLUSRounded1c', fontWeight: FontWeight.w800)),
              ]),
          ]),
        ),
      )),
    ));
    for (var i = 0; i < 70; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await shot(tester, key, 'moods');
  });
}
