// Gnomonic camera for the sky map.

import 'dart:math' as math;

import 'package:flutter/material.dart';

class SkyVector3 {
  const SkyVector3(this.x, this.y, this.z);

  final double x, y, z;

  double get length => math.sqrt(x * x + y * y + z * z);

  SkyVector3 get normalized {
    final double l = length;
    return l == 0 ? const SkyVector3(0, 0, 0) : SkyVector3(x / l, y / l, z / l);
  }

  double dot(SkyVector3 o) => x * o.x + y * o.y + z * o.z;

  SkyVector3 cross(SkyVector3 o) => SkyVector3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );
}

class SkyProjected {
  const SkyProjected(this.offset, this.depth);

  final Offset offset;
  final double depth;

  bool get front => depth >= 0;
}

class SkyGlobeCamera {
  SkyGlobeCamera({
    required double azimuth,
    required double altitude,
    required this.size,
    required this.zoom,
  })  : center = _vec(altitude, azimuth),
        right = _right(altitude, azimuth),
        up = _up(altitude, azimuth);

  final double zoom;
  final Size size;
  final SkyVector3 center, right, up;

  double get radius => size.shortestSide * 0.46 * zoom;

  SkyProjected project(double altitude, double azimuth) {
    final SkyVector3 p = _vec(altitude, azimuth);
    final double x = p.dot(right);
    final double y = p.dot(up);
    final double depth = p.dot(center);
    return SkyProjected(
      Offset(size.width / 2 + x * radius, size.height / 2 - y * radius),
      depth,
    );
  }

  static SkyVector3 _vec(double altitude, double azimuth) {
    final double a = altitude * math.pi / 180.0;
    final double z = azimuth * math.pi / 180.0;
    return SkyVector3(
      math.cos(a) * math.sin(z),
      math.cos(a) * math.cos(z),
      math.sin(a),
    );
  }

  static SkyVector3 _right(double altitude, double azimuth) {
    final SkyVector3 c = _vec(altitude, azimuth);
    SkyVector3 r = c.cross(const SkyVector3(0, 0, 1));
    if (r.length < 0.001) r = const SkyVector3(1, 0, 0);
    return r.normalized;
  }

  static SkyVector3 _up(double altitude, double azimuth) {
    final SkyVector3 c = _vec(altitude, azimuth);
    SkyVector3 r = c.cross(const SkyVector3(0, 0, 1));
    if (r.length < 0.001) r = const SkyVector3(1, 0, 0);
    return r.cross(c).normalized;
  }
}

class SkyCamera {
  SkyCamera({
    required double azimuth,
    required double altitude,
    required this.size,
    required this.zoom,
  })  : center = _vec(altitude, azimuth),
        right = _right(altitude, azimuth),
        up = _up(altitude, azimuth);

  final double zoom;
  final Size size;
  final SkyVector3 center, right, up;

  double get focal => size.shortestSide * 0.55 * zoom;

  Offset? project(double altitude, double azimuth) {
    final SkyVector3 p = _vec(altitude, azimuth);
    final double dot = p.dot(center);
    if (dot <= 0.08) return null;
    final double x = p.dot(right) / dot;
    final double y = p.dot(up) / dot;
    return Offset(
      size.width / 2 + x * focal,
      size.height / 2 - y * focal,
    );
  }

  static SkyVector3 _vec(double altitude, double azimuth) {
    final double a = altitude * math.pi / 180.0;
    final double z = azimuth * math.pi / 180.0;
    return SkyVector3(
      math.cos(a) * math.sin(z),
      math.cos(a) * math.cos(z),
      math.sin(a),
    );
  }

  static SkyVector3 _right(double altitude, double azimuth) {
    final SkyVector3 c = _vec(altitude, azimuth);
    SkyVector3 r = c.cross(const SkyVector3(0, 0, 1));
    if (r.length < 0.001) r = const SkyVector3(1, 0, 0);
    return r.normalized;
  }

  static SkyVector3 _up(double altitude, double azimuth) {
    final SkyVector3 c = _vec(altitude, azimuth);
    SkyVector3 r = c.cross(const SkyVector3(0, 0, 1));
    if (r.length < 0.001) r = const SkyVector3(1, 0, 0);
    return r.cross(c).normalized;
  }
}
