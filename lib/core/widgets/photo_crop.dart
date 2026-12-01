import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'glass_ui.dart';

/// Opens the crop screen for [bytes] and returns a square PNG of the framed
/// area, or null when cancelled. Profile photos are shown in a circle, so
/// the frame is a circle inside the square that is saved.
Future<Uint8List?> cropPhoto(BuildContext context, Uint8List bytes) =>
    Navigator.of(context, rootNavigator: true).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PhotoCropScreen(bytes: bytes),
      ),
    );

/// The part of the image (in image pixels) that is visible in a square
/// [viewport], given how the image was first fitted ([coverScale]: image
/// pixels → viewport points so the image just covers the viewport) and the
/// user's pan/zoom [transform].
Rect cropRectFor({
  required double viewport,
  required double coverScale,
  required Matrix4 transform,
}) {
  final zoom = transform.getMaxScaleOnAxis();
  final t = transform.getTranslation();
  final perPixel = zoom * coverScale; // viewport points per image pixel
  return Rect.fromLTWH(
    -t.x / perPixel,
    -t.y / perPixel,
    viewport / perPixel,
    viewport / perPixel,
  );
}

class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({
    super.key,
    required this.bytes,
    this.outputSize = 512,
  });

  final Uint8List bytes;

  /// Width and height of the saved square, in pixels.
  final int outputSize;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _controller = TransformationController();
  ui.Image? _image;
  String? _error;
  bool _saving = false;
  double _viewport = 0;
  double _coverScale = 1;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.bytes);
      final frame = await codec.getNextFrame();
      if (mounted) setState(() => _image = frame.image);
    } catch (_) {
      if (mounted) setState(() => _error = "This image can't be opened.");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _image?.dispose();
    super.dispose();
  }

  /// Centres the image so it just covers the square frame.
  void _fit(double viewport) {
    final img = _image!;
    final cover = viewport / math.min(img.width, img.height);
    if (viewport == _viewport && cover == _coverScale) return;
    _viewport = viewport;
    _coverScale = cover;
    final w = img.width * cover;
    final h = img.height * cover;
    // Applied after this frame: changing the controller notifies the
    // viewer, which must not happen while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.value = Matrix4.identity()
        ..translateByDouble((viewport - w) / 2, (viewport - h) / 2, 0, 1);
    });
  }

  Future<void> _done() async {
    final img = _image;
    if (img == null || _saving) return;
    setState(() => _saving = true);
    final src = cropRectFor(
      viewport: _viewport,
      coverScale: _coverScale,
      transform: _controller.value,
    );
    final size = widget.outputSize.toDouble();
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      img,
      src,
      Rect.fromLTWH(0, 0, size, size),
      Paint()..filterQuality = FilterQuality.high,
    );
    final out = await recorder.endRecording().toImage(
      widget.outputSize,
      widget.outputSize,
    );
    final png = await out.toByteData(format: ui.ImageByteFormat.png);
    out.dispose();
    if (!mounted) return;
    Navigator.of(context).pop(png?.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final img = _image;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: GAppBar(
        title: const Text('Crop photo'),
        actions: [
          HeaderTextButton(
            label: 'Done',
            onPressed: img == null ? null : _done,
            busy: _saving,
          ),
        ],
      ),
      body: SafeArea(
        child: _error != null
            ? Center(
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white),
                ),
              )
            : img == null
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, c) {
                  final viewport = math.min(c.maxWidth, c.maxHeight - 72) - 32;
                  _fit(viewport);
                  return Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: SizedBox.square(
                            dimension: viewport,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRect(
                                  child: InteractiveViewer(
                                    transformationController: _controller,
                                    constrained: false,
                                    minScale: 1,
                                    maxScale: 6,
                                    boundaryMargin: EdgeInsets.zero,
                                    child: SizedBox(
                                      width: img.width * _coverScale,
                                      height: img.height * _coverScale,
                                      child: RawImage(
                                        image: img,
                                        fit: BoxFit.fill,
                                        filterQuality: FilterQuality.medium,
                                      ),
                                    ),
                                  ),
                                ),
                                const IgnorePointer(
                                  child: CustomPaint(painter: _CircleFrame()),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: Text(
                          'Pinch to zoom and drag to frame the face.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

/// Dims everything outside the circle the avatar will show.
class _CircleFrame extends CustomPainter {
  const _CircleFrame();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Path()..addOval(rect.deflate(1));
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      circle,
    );
    canvas.drawPath(outside, Paint()..color = Colors.black54);
    canvas.drawPath(
      circle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white70,
    );
  }

  @override
  bool shouldRepaint(_CircleFrame oldDelegate) => false;
}
