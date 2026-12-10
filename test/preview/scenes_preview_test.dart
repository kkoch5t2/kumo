// Renders every Write About the Photo scene to /tmp/kumo_preview for visual review.
@Tags(['preview'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumo/data/content.dart';
import 'package:kumo/ui/scenes.dart';
import 'package:material_ui/material_ui.dart';

/// Preview renders are opt-in: KUMO_PREVIEW=1 flutter test test/preview
final _skip = Platform.environment['KUMO_PREVIEW'] != '1';

void main() {
  testWidgets(skip: _skip, 'photo scenes sheet', (tester) async {
    tester.view.physicalSize = const Size(1000, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      home: Material(
        child: RepaintBoundary(
          key: key,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Wrap(spacing: 12, runSpacing: 12, children: [
              for (final it in kPhotos) SizedBox(width: 235, child: Scene(it.scene!)),
            ]),
          ),
        ),
      ),
    ));
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await tester.runAsync(() => boundary.toImage(pixelRatio: 2));
    final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
    Directory('/tmp/kumo_preview').createSync(recursive: true);
    File('/tmp/kumo_preview/scenes.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
