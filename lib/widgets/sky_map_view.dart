// Gesture surface for the 3D sky map: drag to look around, pinch to zoom.

import 'package:flutter/material.dart';

import '../engine/sky_frame.dart';
import '../theme/design_tokens.dart';
import 'sky_map_painter.dart';

class SkyMapView extends StatefulWidget {
  const SkyMapView({super.key, required this.frame});

  final SkyFrame frame;

  @override
  State<SkyMapView> createState() => _SkyMapViewState();
}

class _SkyMapViewState extends State<SkyMapView> {
  late double _az, _alt;
  double _zoom = 1.0;
  double _startZoom = 1.0;
  bool _grid = true;
  bool _labels = true;
  bool _below = false;
  String _frameKey = '';

  @override
  void initState() {
    super.initState();
    _resetCamera();
  }

  @override
  void didUpdateWidget(covariant SkyMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_keyOf(widget.frame) != _frameKey) _resetCamera();
  }

  String _keyOf(SkyFrame frame) =>
      '${frame.utc.millisecondsSinceEpoch}-${frame.latitude}-${frame.longitude}';

  void _resetCamera() {
    _az = widget.frame.lagnaAzimuth;
    _alt = widget.frame.lagnaAltitude.clamp(-60.0, 80.0);
    _zoom = 1.0;
    _frameKey = _keyOf(widget.frame);
  }

  void _reset() => setState(_resetCamera);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1,
          child: GestureDetector(
            onScaleStart: (_) => _startZoom = _zoom,
            onScaleUpdate: (ScaleUpdateDetails details) {
              setState(() {
                double az = _az - details.focalPointDelta.dx * 0.25;
                az %= 360;
                if (az < 0) az += 360;
                _az = az;
                _alt = (_alt + details.focalPointDelta.dy * 0.25)
                    .clamp(-80.0, 80.0);
                _zoom = (_startZoom * details.scale).clamp(0.6, 4.0);
              });
            },
            child: ClipRRect(
              borderRadius: AppRadius.card,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: SkyMapPainter(
                    frame: widget.frame,
                    cameraAz: _az,
                    cameraAlt: _alt,
                    zoom: _zoom,
                    showGrid: _grid,
                    showLabels: _labels,
                    showBelowHorizon: _below,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Wrap(
          spacing: AppSpace.xs,
          runSpacing: AppSpace.xs,
          children: <Widget>[
            FilterChip(
              label: const Text('ग्रिड'),
              selected: _grid,
              onSelected: (bool value) => setState(() => _grid = value),
            ),
            FilterChip(
              label: const Text('नाम'),
              selected: _labels,
              onSelected: (bool value) => setState(() => _labels = value),
            ),
            FilterChip(
              label: const Text('क्षितिज के नीचे'),
              selected: _below,
              onSelected: (bool value) => setState(() => _below = value),
            ),
            ActionChip(
              avatar: const Icon(Icons.my_location, size: 16),
              label: const Text('लग्न पर लौटें'),
              onPressed: _reset,
            ),
          ],
        ),
      ],
    );
  }
}
