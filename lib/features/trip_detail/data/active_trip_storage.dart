import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../stops_and_lines/domain/transit_models.dart';

const _activeTripStorageKey = 'active_trip_v1';

/// Un tramo de bus dentro de un viaje activo.
///
/// Un plan con transbordos se sigue tramo por tramo: el contador de paradas
/// siempre corresponde al bus que la persona está usando en ese momento.
class ActiveTripRide {
  const ActiveTripRide({
    required this.variantStops,
    required this.destinationStopId,
    required this.targetStopName,
    this.boardingStopId,
    this.lineLabel,
    this.externalVariantId,
    this.shape,
  });

  final List<Stop> variantStops;
  final String destinationStopId;
  final String targetStopName;
  final String? boardingStopId;
  final String? lineLabel;
  final int? externalVariantId;
  final Shape? shape;

  Map<String, Object?> toJson() => {
    'stops': [for (final stop in variantStops) _stopToJson(stop)],
    'destinationStopId': destinationStopId,
    'targetStopName': targetStopName,
    'boardingStopId': boardingStopId,
    'lineLabel': lineLabel,
    'externalVariantId': externalVariantId,
    'shape': _shapeToJson(shape),
  };

  static ActiveTripRide? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final stops = _parseStops(value['stops']);
    final destinationStopId = value['destinationStopId'];
    final targetStopName = value['targetStopName'];
    if (stops == null ||
        stops.length < 2 ||
        destinationStopId is! String ||
        stops.indexWhere((stop) => stop.id == destinationStopId) <= 0 ||
        targetStopName is! String) {
      return null;
    }
    return ActiveTripRide(
      variantStops: List.unmodifiable(stops),
      destinationStopId: destinationStopId,
      targetStopName: targetStopName,
      boardingStopId: value['boardingStopId'] is String
          ? value['boardingStopId'] as String
          : null,
      lineLabel: value['lineLabel'] is String
          ? value['lineLabel'] as String
          : null,
      externalVariantId: value['externalVariantId'] is int
          ? value['externalVariantId'] as int
          : null,
      shape: _parseShape(value['shape']),
    );
  }
}

class ActiveTripSnapshot {
  const ActiveTripSnapshot({
    required this.variantStops,
    required this.destinationStopId,
    required this.targetStopName,
    required this.stopsRemaining,
    required this.progressTitle,
    required this.progressBody,
    required this.progressBodySingular,
    required this.alertTitle,
    required this.alertBody,
    required this.backgroundNotificationText,
    this.isAlightAlertSent = false,
    this.boardingStopId,
    this.lineLabel,
    this.externalVariantId,
    this.shape,
    this.pendingRides = const [],
  });

  final List<Stop> variantStops;
  final String destinationStopId;
  final String targetStopName;
  final int stopsRemaining;
  final String progressTitle;
  final String progressBody;
  final String progressBodySingular;
  final String alertTitle;
  final String alertBody;
  final String backgroundNotificationText;
  final bool isAlightAlertSent;

  /// Parada donde la persona subió al bus; permite no volver a contar las
  /// paradas que quedaron antes de la subida.
  final String? boardingStopId;

  /// Línea y variante externa del bus para poder reconocerlo entre las
  /// posiciones GPS públicas mientras el viaje está activo.
  final String? lineLabel;
  final int? externalVariantId;

  /// Trazado del recorrido, usado para calcular el avance de forma robusta.
  final Shape? shape;

  /// Próximos tramos de bus, en orden, cuando el plan tiene transbordos.
  final List<ActiveTripRide> pendingRides;

  bool get hasNextRide => pendingRides.isNotEmpty;

  ActiveTripSnapshot copyWith({int? stopsRemaining, bool? isAlightAlertSent}) =>
      ActiveTripSnapshot(
        variantStops: variantStops,
        destinationStopId: destinationStopId,
        targetStopName: targetStopName,
        stopsRemaining: stopsRemaining ?? this.stopsRemaining,
        progressTitle: progressTitle,
        progressBody: progressBody,
        progressBodySingular: progressBodySingular,
        alertTitle: alertTitle,
        alertBody: alertBody,
        backgroundNotificationText: backgroundNotificationText,
        isAlightAlertSent: isAlightAlertSent ?? this.isAlightAlertSent,
        boardingStopId: boardingStopId,
        lineLabel: lineLabel,
        externalVariantId: externalVariantId,
        shape: shape,
        pendingRides: pendingRides,
      );

  /// Pasa al siguiente tramo de bus conservando los textos de notificación.
  ActiveTripSnapshot advanceToNextRide({required int stopsRemaining}) {
    if (pendingRides.isEmpty) return this;
    final next = pendingRides.first;
    return ActiveTripSnapshot(
      variantStops: next.variantStops,
      destinationStopId: next.destinationStopId,
      targetStopName: next.targetStopName,
      stopsRemaining: stopsRemaining,
      progressTitle: progressTitle,
      progressBody: progressBody,
      progressBodySingular: progressBodySingular,
      alertTitle: alertTitle,
      alertBody: alertBody,
      backgroundNotificationText: backgroundNotificationText,
      isAlightAlertSent: false,
      boardingStopId: next.boardingStopId,
      lineLabel: next.lineLabel,
      externalVariantId: next.externalVariantId,
      shape: next.shape,
      pendingRides: List.unmodifiable(pendingRides.skip(1)),
    );
  }

  Map<String, Object?> toJson() => {
    'stops': [for (final stop in variantStops) _stopToJson(stop)],
    'destinationStopId': destinationStopId,
    'targetStopName': targetStopName,
    'stopsRemaining': stopsRemaining,
    'progressTitle': progressTitle,
    'progressBody': progressBody,
    'progressBodySingular': progressBodySingular,
    'alertTitle': alertTitle,
    'alertBody': alertBody,
    'backgroundNotificationText': backgroundNotificationText,
    'isAlightAlertSent': isAlightAlertSent,
    'boardingStopId': boardingStopId,
    'lineLabel': lineLabel,
    'externalVariantId': externalVariantId,
    'shape': _shapeToJson(shape),
    'pendingRides': [for (final ride in pendingRides) ride.toJson()],
  };

  static ActiveTripSnapshot? fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final stops = _parseStops(value['stops']);
    final destinationStopId = value['destinationStopId'];
    final targetStopName = value['targetStopName'];
    final stopsRemaining = value['stopsRemaining'];
    final progressTitle = value['progressTitle'];
    final progressBody = value['progressBody'];
    final progressBodySingular = value['progressBodySingular'];
    final alertTitle = value['alertTitle'];
    final alertBody = value['alertBody'];
    final backgroundNotificationText = value['backgroundNotificationText'];
    if (stops == null) return null;
    final destinationIndex = stops.indexWhere(
      (stop) => stop.id == destinationStopId,
    );
    if (stops.length < 2 ||
        destinationIndex <= 0 ||
        stopsRemaining is! int ||
        stopsRemaining < 0 ||
        stopsRemaining > destinationIndex ||
        targetStopName is! String ||
        progressTitle is! String ||
        progressBody is! String ||
        progressBodySingular is! String ||
        alertTitle is! String ||
        alertBody is! String ||
        backgroundNotificationText is! String) {
      return null;
    }

    final rawPendingRides = value['pendingRides'];
    final pendingRides = <ActiveTripRide>[];
    if (rawPendingRides is List) {
      for (final rawRide in rawPendingRides) {
        final ride = ActiveTripRide.fromJson(rawRide);
        if (ride != null) pendingRides.add(ride);
      }
    }

    return ActiveTripSnapshot(
      variantStops: List.unmodifiable(stops),
      destinationStopId: destinationStopId as String,
      targetStopName: targetStopName,
      stopsRemaining: stopsRemaining,
      progressTitle: progressTitle,
      progressBody: progressBody,
      progressBodySingular: progressBodySingular,
      alertTitle: alertTitle,
      alertBody: alertBody,
      backgroundNotificationText: backgroundNotificationText,
      isAlightAlertSent: value['isAlightAlertSent'] == true,
      boardingStopId: value['boardingStopId'] is String
          ? value['boardingStopId'] as String
          : null,
      lineLabel: value['lineLabel'] is String
          ? value['lineLabel'] as String
          : null,
      externalVariantId: value['externalVariantId'] is int
          ? value['externalVariantId'] as int
          : null,
      shape: _parseShape(value['shape']),
      pendingRides: List.unmodifiable(pendingRides),
    );
  }
}

abstract interface class ActiveTripStorage {
  Future<ActiveTripSnapshot?> read();
  Future<void> write(ActiveTripSnapshot snapshot);
  Future<void> clear();
}

class SharedPreferencesActiveTripStorage implements ActiveTripStorage {
  @override
  Future<ActiveTripSnapshot?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_activeTripStorageKey);
    if (encoded == null) return null;
    try {
      final snapshot = ActiveTripSnapshot.fromJson(jsonDecode(encoded));
      if (snapshot != null) return snapshot;
    } on FormatException {
      // Drop only a malformed active-trip record; other preferences are intact.
    }
    await preferences.remove(_activeTripStorageKey);
    return null;
  }

  @override
  Future<void> write(ActiveTripSnapshot snapshot) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _activeTripStorageKey,
      jsonEncode(snapshot.toJson()),
    );
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_activeTripStorageKey);
  }
}

Map<String, Object?> _stopToJson(Stop stop) => {
  'id': stop.id,
  'name': stop.name,
  'latitude': stop.latitude,
  'longitude': stop.longitude,
  'code': stop.code,
  'description': stop.description,
};

List<Stop>? _parseStops(Object? rawStops) {
  if (rawStops is! List) return null;
  final stops = <Stop>[];
  for (final rawStop in rawStops) {
    if (rawStop is! Map<String, dynamic>) return null;
    final latitude = _asDouble(rawStop['latitude']);
    final longitude = _asDouble(rawStop['longitude']);
    final id = rawStop['id'];
    final name = rawStop['name'];
    if (latitude == null ||
        longitude == null ||
        id is! String ||
        name is! String ||
        !latitude.isFinite ||
        !longitude.isFinite) {
      return null;
    }
    stops.add(
      Stop(
        id: id,
        name: name,
        latitude: latitude,
        longitude: longitude,
        code: rawStop['code'] is String ? rawStop['code'] as String : '',
        description: rawStop['description'] is String
            ? rawStop['description'] as String
            : '',
      ),
    );
  }
  return stops;
}

Map<String, Object?>? _shapeToJson(Shape? shape) => shape == null
    ? null
    : {
        'id': shape.id,
        'points': [
          for (final point in shape.points) [point.latitude, point.longitude],
        ],
      };

Shape? _parseShape(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  final rawPoints = value['points'];
  if (rawPoints is! List || rawPoints.length < 2 || rawPoints.length > 10000) {
    return null;
  }
  final points = <ShapePoint>[];
  for (var index = 0; index < rawPoints.length; index++) {
    final rawPoint = rawPoints[index];
    if (rawPoint is! List || rawPoint.length < 2) return null;
    final latitude = _asDouble(rawPoint[0]);
    final longitude = _asDouble(rawPoint[1]);
    if (latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }
    points.add(ShapePoint(latitude, longitude, index));
  }
  final id = value['id'];
  return Shape(id: id is String ? id : '', points: List.unmodifiable(points));
}

double? _asDouble(Object? value) => switch (value) {
  num number => number.toDouble(),
  String text => double.tryParse(text),
  _ => null,
};
