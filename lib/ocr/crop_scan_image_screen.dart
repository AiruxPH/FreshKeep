import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/food_photo.dart';

/// Pure-Flutter interactive crop screen for isolating a product name or printed
/// expiry date on packaged grocery labels (works on both Android and Web).
class CropScanImageScreen extends StatefulWidget {
  const CropScanImageScreen({super.key, required this.photo});

  final FoodPhoto photo;

  @override
  State<CropScanImageScreen> createState() => _CropScanImageScreenState();
}

class _CropScanImageScreenState extends State<CropScanImageScreen> {
  ui.Image? _decoded;
  bool _loading = true;
  bool _cropping = false;
  // Normalized crop rectangle in [0..1] image coordinates.
  Rect _crop = const Rect.fromLTRB(0.08, 0.15, 0.92, 0.85);
  String? _error;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.photo.bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _decoded = frame.image;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not decode image for cropping. Use full image instead.';
      });
    }
  }

  @override
  void dispose() {
    _decoded?.dispose();
    super.dispose();
  }

  Future<void> _cropAndReturn() async {
    final image = _decoded;
    if (image == null || _cropping) return;
    setState(() => _cropping = true);
    try {
      final src = Rect.fromLTRB(
        (_crop.left * image.width).clamp(0, image.width - 1).toDouble(),
        (_crop.top * image.height).clamp(0, image.height - 1).toDouble(),
        (_crop.right * image.width).clamp(1, image.width).toDouble(),
        (_crop.bottom * image.height).clamp(1, image.height).toDouble(),
      );
      final outW = math.max(1, src.width.round());
      final outH = math.max(1, src.height.round());
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        src,
        Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final cropped = await picture.toImage(outW, outH);
      final byteData = await cropped.toByteData(format: ui.ImageByteFormat.png);
      cropped.dispose();
      picture.dispose();
      if (byteData == null) {
        if (mounted) Navigator.pop(context, widget.photo.bytes);
        return;
      }
      final bytes = Uint8List.view(byteData.buffer);
      if (mounted) Navigator.pop(context, bytes);
    } catch (_) {
      if (mounted) {
        setState(() {
          _cropping = false;
          _error = 'Cropping failed. Tap "Use full image" to continue.';
        });
      }
    }
  }

  void _moveCorner(_Corner corner, Offset delta, Size displaySize) {
    const minSize = 0.12;
    final dx = delta.dx / displaySize.width;
    final dy = delta.dy / displaySize.height;
    setState(() {
      var l = _crop.left;
      var t = _crop.top;
      var r = _crop.right;
      var b = _crop.bottom;
      switch (corner) {
        case _Corner.topLeft:
          l = (l + dx).clamp(0.0, r - minSize);
          t = (t + dy).clamp(0.0, b - minSize);
        case _Corner.topRight:
          r = (r + dx).clamp(l + minSize, 1.0);
          t = (t + dy).clamp(0.0, b - minSize);
        case _Corner.bottomLeft:
          l = (l + dx).clamp(0.0, r - minSize);
          b = (b + dy).clamp(t + minSize, 1.0);
        case _Corner.bottomRight:
          r = (r + dx).clamp(l + minSize, 1.0);
          b = (b + dy).clamp(t + minSize, 1.0);
      }
      _crop = Rect.fromLTRB(l, t, r, b);
    });
  }

  void _panBox(Offset delta, Size displaySize) {
    final dx = delta.dx / displaySize.width;
    final dy = delta.dy / displaySize.height;
    final w = _crop.width;
    final h = _crop.height;
    final l = (_crop.left + dx).clamp(0.0, 1.0 - w);
    final t = (_crop.top + dy).clamp(0.0, 1.0 - h);
    setState(() => _crop = Rect.fromLTWH(l, t, w, h));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Crop label area'),
        actions: [
          TextButton(
            onPressed: _cropping
                ? null
                : () => setState(() => _crop = const Rect.fromLTRB(0, 0, 1, 1)),
            child: const Text('Reset full'),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: Text(
                'Preparing crop…',
                style: TextStyle(color: Colors.white),
              ),
            )
          : _error != null || _decoded == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error ?? 'Unable to preview image.',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final imgW = _decoded!.width.toDouble();
                  final imgH = _decoded!.height.toDouble();
                  final scale = math.min(
                    constraints.maxWidth / imgW,
                    constraints.maxHeight / imgH,
                  );
                  final displaySize = Size(imgW * scale, imgH * scale);
                  final rect = Rect.fromLTRB(
                    _crop.left * displaySize.width,
                    _crop.top * displaySize.height,
                    _crop.right * displaySize.width,
                    _crop.bottom * displaySize.height,
                  );
                  return SizedBox(
                    width: displaySize.width,
                    height: displaySize.height,
                    child: Stack(
                      children: [
                        Image.memory(
                          widget.photo.bytes,
                          width: displaySize.width,
                          height: displaySize.height,
                          fit: BoxFit.fill,
                        ),
                        Positioned.fill(
                          child: CustomPaint(painter: _CropMaskPainter(rect)),
                        ),
                        Positioned.fromRect(
                          rect: rect,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanUpdate: (d) => _panBox(d.delta, displaySize),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        _handle(rect.topLeft, _Corner.topLeft, displaySize),
                        _handle(rect.topRight, _Corner.topRight, displaySize),
                        _handle(
                          rect.bottomLeft,
                          _Corner.bottomLeft,
                          displaySize,
                        ),
                        _handle(
                          rect.bottomRight,
                          _Corner.bottomRight,
                          displaySize,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.black,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              TextButton(
                onPressed: _cropping
                    ? null
                    : () => Navigator.pop(context, widget.photo.bytes),
                child: const Text(
                  'Use full image',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('crop-and-scan'),
                  onPressed: _cropping || _decoded == null
                      ? null
                      : _cropAndReturn,
                  icon: const Icon(Icons.crop),
                  label: Text(_cropping ? 'Cropping…' : 'Crop & scan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _handle(Offset center, _Corner corner, Size displaySize) {
    const size = 28.0;
    return Positioned(
      left: (center.dx - size / 2).clamp(0.0, displaySize.width - size),
      top: (center.dy - size / 2).clamp(0.0, displaySize.height - size),
      width: size,
      height: size,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (d) => _moveCorner(corner, d.delta, displaySize),
        child: Center(
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black, width: 1.5),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

class _CropMaskPainter extends CustomPainter {
  _CropMaskPainter(this.hole);
  final Rect hole;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRect(hole)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = Colors.black54);
  }

  @override
  bool shouldRepaint(_CropMaskPainter oldDelegate) => oldDelegate.hole != hole;
}
