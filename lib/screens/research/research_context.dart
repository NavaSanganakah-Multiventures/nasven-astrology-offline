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
  });

  final DateTime baseUtc;
  final int offsetHours;
  final double latitude;
  final double longitude;
  final String placeName;
  final double tzOffset;

  DateTime get utc => baseUtc.add(Duration(hours: offsetHours));
  DateTime get local => utc.add(Duration(minutes: (tzOffset * 60).round()));

  ResearchContext copyWith({
    DateTime? baseUtc,
    int? offsetHours,
    double? latitude,
    double? longitude,
    String? placeName,
    double? tzOffset,
  }) =>
      ResearchContext(
        baseUtc: baseUtc ?? this.baseUtc,
        offsetHours: offsetHours ?? this.offsetHours,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        placeName: placeName ?? this.placeName,
        tzOffset: tzOffset ?? this.tzOffset,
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

  void setBaseTime(DateTime utc) {
    value = value.copyWith(baseUtc: utc, offsetHours: 0);
  }

  void setOffset(int hours) {
    value = value.copyWith(offsetHours: hours);
  }
}
