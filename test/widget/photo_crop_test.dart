import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simkeeper/core/widgets/photo_crop.dart';

import '../helpers/app_harness.dart';

Future<Uint8List> _png(int w, int h) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = const Color(0xFF3D5AFE),
  );
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  group('crop maths', () {
    // A 1200×800 photo in a 300-point frame: it is fitted to 450×300.
    const viewport = 300.0;
    const cover = 300 / 800;

    test('the first frame is the centred square', () {
      final rect = cropRectFor(
        viewport: viewport,
        coverScale: cover,
        transform: Matrix4.identity()..translateByDouble(-75, 0, 0, 1),
      );
      expect(rect.left, closeTo(200, 1e-9));
      expect(rect.top, closeTo(0, 1e-9));
      expect(rect.width, closeTo(800, 1e-9));
      expect(rect.height, closeTo(800, 1e-9));
    });

    test('zooming in frames a smaller area', () {
      final rect = cropRectFor(
        viewport: viewport,
        coverScale: cover,
        transform: Matrix4.identity()
          ..translateByDouble(-150, -100, 0, 1)
          ..scaleByDouble(2, 2, 1, 1),
      );
      expect(rect.width, closeTo(400, 1e-9));
      expect(rect.left, closeTo(200, 1e-9));
      expect(rect.top, closeTo(400 / 3, 1e-9));
    });
  });

  testWidgets('the crop screen returns a square PNG', (tester) async {
    await pumpApp(tester);
    final bytes = (await tester.runAsync(() => _png(400, 200)))!;
    late Future<Uint8List?> result;
    final context = tester.element(find.byTooltip('Connections'));
    result = cropPhoto(context, bytes);
    // Decoding the image happens off the test clock.
    for (var i = 0; i < 20 && find.text('Crop photo').evaluate().isEmpty; i++) {
      await settle(tester, 5);
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await settle(tester, 10);
    expect(
      find.text('Pinch to zoom and drag to frame the face.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Done'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await settle(tester, 10);
    final png = (await tester.runAsync(() => result))!;
    expect(png, isNotNull);
    final codec = (await tester.runAsync(() => ui.instantiateImageCodec(png)))!;
    final frame = (await tester.runAsync(codec.getNextFrame))!;
    expect(frame.image.width, 512);
    expect(frame.image.height, 512);
  });
}
