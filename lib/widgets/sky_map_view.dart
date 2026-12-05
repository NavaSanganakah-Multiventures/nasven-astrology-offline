// Gesture surface for the 3D sky map: drag to look around, pinch to zoom,
// tap a body for its alt/az, and centre on any planet.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/sky_frame.dart';
import '../theme/design_tokens.dart';
import 'sky_globe_painter.dart';
import 'sky_map_geometry.dart';
import 'sky_map_painter.dart';
import 'sky_search_sheet.dart';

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
  bool _below = true;
  bool _globe = true;
  String _placeKey = '';
  final GlobalKey _mapKey = GlobalKey();
  SkyBody? _body;
  SkyStar? _star;

  @override
  void initState() {
    super.initState();
    _resetCamera();
  }

  @override
  void didUpdateWidget(covariant SkyMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_keyOf(widget.frame) != _placeKey) {
      _resetCamera();
      _body = null;
      _star = null;
      return;
    }
    // A live tick changes the time but not the place: keep the camera and the
    // selected object, and refresh that object's alt/az.
    if (_body != null) _body = _findBody(_body!.id);
    if (_star != null) _star = _findStar(_star!.name);
  }

  String _keyOf(SkyFrame frame) => '${frame.latitude}-${frame.longitude}';

  void _resetCamera() {
    _az = widget.frame.lagnaAzimuth;
    _alt = widget.frame.lagnaAltitude.clamp(-60.0, 80.0);
    _zoom = 1.0;
    _placeKey = _keyOf(widget.frame);
  }

  void _reset() => setState(_resetCamera);

  SkyBody? _findBody(String id) {
    for (final SkyBody body in widget.frame.bodies) {
      if (body.id == id) return body;
    }
    return null;
  }

  SkyStar? _findStar(String name) {
    for (final SkyStar star in widget.frame.stars) {
      if (star.name == name) return star;
    }
    return null;
  }

  void _centerOnBody(SkyBody body) {
    setState(() {
      _az = body.azimuth;
      _alt = body.altitude.clamp(-80.0, 80.0);
      _zoom = math.max(_zoom, 1.15);
      if (body.altitude < 0) _below = true;
      _body = body;
      _star = null;
    });
  }

  void _inspect(Offset local) {
    final RenderBox? box =
        _mapKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final SkyCamera? dome = _globe
        ? null
        : SkyCamera(
            azimuth: _az,
            altitude: _alt,
            size: box.size,
            zoom: _zoom,
          );
    final SkyGlobeCamera? globe = _globe
        ? SkyGlobeCamera(
            azimuth: _az,
            altitude: _alt,
            size: box.size,
            zoom: _zoom,
          )
        : null;
    Offset? project(double altitude, double azimuth) {
      if (globe != null) {
        final SkyProjected p = globe.project(altitude, azimuth);
        return p.front ? p.offset : null;
      }
      return dome!.project(altitude, azimuth);
    }

    SkyBody? bestBody;
    double bestBodyDistance = 26;
    for (final SkyBody body in widget.frame.bodies) {
      if (body.altitude < 0 && !_below) continue;
      final Offset? p = project(body.altitude, body.azimuth);
      if (p == null) continue;
      final double d = (p - local).distance;
      if (d < bestBodyDistance) {
        bestBodyDistance = d;
        bestBody = body;
      }
    }
    SkyStar? bestStar;
    if (bestBody == null) {
      double bestStarDistance = 18;
      for (final SkyStar star in widget.frame.stars) {
        if (star.altitude < 0 && !_below) continue;
        final Offset? p = project(star.altitude, star.azimuth);
        if (p == null) continue;
        final double d = (p - local).distance;
        if (d < bestStarDistance) {
          bestStarDistance = d;
          bestStar = star;
        }
      }
    }
    setState(() {
      _body = bestBody;
      _star = bestStar;
    });
  }

  Future<void> _openSearch() async {
    final SkyTarget? target = await showSkySearch(context, widget.frame);
    if (target == null || !mounted) return;
    setState(() {
      _az = target.azimuth;
      _alt = target.altitude.clamp(-80.0, 80.0);
      _zoom = math.max(_zoom, 1.15);
    });
  }

  Widget _cameraBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        'दिगंश ${_az.round()}° · ऊँचाई ${_alt.round()}° · '
        '${_zoom.toStringAsFixed(1)}x',
        style: const TextStyle(color: Colors.white70, fontSize: 9),
      ),
    );
  }

  Widget _searchButton() {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: 'आकाश में खोजें',
        icon: const Icon(Icons.search, color: Colors.white, size: 20),
        onPressed: _openSearch,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: GestureDetector(
                  onTapUp: (TapUpDetails details) =>
                      _inspect(details.localPosition),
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
                      child: SizedBox.expand(
                        key: _mapKey,
                        child: CustomPaint(
                          painter: _globe
                              ? SkyGlobePainter(
                                  frame: widget.frame,
                                  cameraAz: _az,
                                  cameraAlt: _alt,
                                  zoom: _zoom,
                                  showGrid: _grid,
                                  showLabels: _labels,
                                  showBelowHorizon: _below,
                                )
                              : SkyMapPainter(
                                  frame: widget.frame,
                                  cameraAz: _az,
                                  cameraAlt: _alt,
                                  zoom: _zoom,
                                  showGrid: _grid,
                                  showLabels: _labels,
                                  showBelowHorizon: _below,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(top: 8, left: 8, child: _searchButton()),
              Positioned(bottom: 8, left: 8, child: _cameraBadge()),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              ActionChip(
                avatar: const Icon(Icons.my_location, size: 16),
                label: const Text('लग्न'),
                onPressed: _reset,
              ),
              const SizedBox(width: 6),
              for (final SkyBody body in widget.frame.bodies) ...<Widget>[
                ActionChip(
                  label: Text(body.nameHindi),
                  onPressed: () => _centerOnBody(body),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Wrap(
          spacing: AppSpace.xs,
          runSpacing: AppSpace.xs,
          children: <Widget>[
            ChoiceChip(
              label: const Text('ग्लोब'),
              selected: _globe,
              onSelected: (_) => setState(() => _globe = true),
            ),
            ChoiceChip(
              label: const Text('डोम'),
              selected: !_globe,
              onSelected: (_) => setState(() => _globe = false),
            ),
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
          ],
        ),
        if (_body != null) _bodyInfo(context, _body!),
        if (_star != null) _starInfo(context, _star!),
      ],
    );
  }

  Widget _bodyInfo(BuildContext context, SkyBody body) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        dense: true,
        leading: Icon(Icons.public, color: colors.primary),
        title: Text('${body.nameHindi} · ${body.retrograde ? 'वक्री' : 'मार्गी'}'),
        subtitle: Text(
          'ऊँचाई ${body.altitude.toStringAsFixed(1)}° · '
          'दिगंश ${body.azimuth.toStringAsFixed(1)}° · '
          'क्रान्ति ${body.dec.toStringAsFixed(1)}°'
          '${body.distanceAu > 0 ? ' · ${body.distanceAu.toStringAsFixed(3)} AU' : ''}',
        ),
        trailing: IconButton(
          tooltip: 'बंद करें',
          icon: const Icon(Icons.close, size: 18),
          onPressed: () => setState(() => _body = null),
        ),
      ),
    );
  }

  Widget _starInfo(BuildContext context, SkyStar star) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        dense: true,
        leading: Icon(Icons.star, color: colors.secondary),
        title: Text(star.name),
        subtitle: Text(
          'ऊँचाई ${star.altitude.toStringAsFixed(1)}° · '
          'दिगंश ${star.azimuth.toStringAsFixed(1)}° · '
          'चमक ${star.magnitude.toStringAsFixed(2)}',
        ),
        trailing: IconButton(
          tooltip: 'बंद करें',
          icon: const Icon(Icons.close, size: 18),
          onPressed: () => setState(() => _star = null),
        ),
      ),
    );
  }
}
