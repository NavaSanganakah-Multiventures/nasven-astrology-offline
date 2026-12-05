// Shared state for the three Research tabs.

import 'package:flutter/foundation.dart';

class ResearchContext {
  const ResearchContext({
    required this.baseUtc,
    required this.offsetHours,
    required this.latitude,
    required this.longitude,
    required this.placeName,
    required this.tzOffset,
    this.live = false,
  });

  final DateTime baseUtc;
  final int offsetHours;
  final double latitude;
  final double longitude;
  final String placeName;
  final double tzOffset;
  final bool live;

  DateTime get utc => baseUtc.add(Duration(hours: offsetHours));
  DateTime get local => utc.add(Duration(minutes: (tzOffset * 60).round()));

  ResearchContext copyWith({
    DateTime? baseUtc,
    int? offsetHours,
    double? latitude,
    double? longitude,
    String? placeName,
    double? tzOffset,
    bool? live,
  }) =>
      ResearchContext(
        baseUtc: baseUtc ?? this.baseUtc,
        offsetHours: offsetHours ?? this.offsetHours,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        placeName: placeName ?? this.placeName,
        tzOffset: tzOffset ?? this.tzOffset,
        live: live ?? this.live,
      );
}

class ResearchController extends ValueNotifier<ResearchContext> {
  ResearchController(super.value);

  void setPlace({
    required double latitude,
    required double longitude,
    required String placeName,
    required double tzOffset,
  }) {
    value = value.copyWith(
      latitude: latitude,
      longitude: longitude,
      placeName: placeName,
      tzOffset: tzOffset,
    );
  }

  /// Manual time changes pause the live sky.
  void setBaseTime(DateTime utc) {
    value = value.copyWith(baseUtc: utc, offsetHours: 0);
  }

  void setOffset(int hours) {
    value = value.copyWith(offsetHours: hours, live: false);
  }

  void setLive(bool live) {
    value = live
        ? value.copyWith(
            live: true,
            baseUtc: DateTime.now().toUtc(),
            offsetHours: 0,
          )
        : value.copyWith(live: false);
  }
}
