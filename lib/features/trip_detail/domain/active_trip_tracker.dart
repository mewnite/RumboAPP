import 'dart:math' as math;

import '../../stops_and_lines/domain/transit_models.dart';

class ActiveTripProgress {
  const ActiveTripProgress({
    required this.stopsRemaining,
    required this.distanceToDestinationMeters,
    required this.shouldAlert,
    this.nextStopName,
    this.progress = 0,
  });

  final int stopsRemaining;
  final double distanceToDestinationMeters;
  final bool shouldAlert;

  /// Nombre de la próxima parada del recorrido, si se conoce.
  final String? nextStopName;

  /// Avance entre la parada de subida y la de bajada, de 0 a 1.
  final double progress;
}

/// Tracks forward progress along an ordered variant stop sequence.
///
/// El progreso combina dos señales:
/// 1. La proyección de la ubicación sobre el trazado (shape) del recorrido.
/// 2. La proximidad a las paradas como respaldo cuando no hay trazado.
///
/// La asociación con el bus que se está usando la resuelve el controlador con
/// [matchRideBus]; el tracker solo elige la mejor posición disponible.
class ActiveTripTracker {
  ActiveTripTracker({
    required List<Stop> stops,
    required this.destinationStopId,
    this.boardingStopId,
    Shape? shape,
    int? initialFurthestIndex,
    this.passedStopToleranceMeters = 18,
  }) : stops = List.unmodifiable(stops),
       destinationIndex = stops.indexWhere(
         (stop) => stop.id == destinationStopId,
       ),
       boardingIndex = boardingStopId == null
           ? -1
           : stops.indexWhere((stop) => stop.id == boardingStopId),
       _shape = shape != null && shape.points.length >= 2 ? shape : null,
       _stopDistances = _projectStops(stops, shape) {
    final boarding = boardingIndex < 0 ? 0 : boardingIndex;
    final maxIndex = math.max(0, destinationIndex);
    _initialFurthestIndex = math.min(
      math.max(0, initialFurthestIndex ?? boarding),
      maxIndex,
    );
    _furthestIndex = _initialFurthestIndex;
  }

  static const _maxStopsPerAdvance = 8;

  final List<Stop> stops;
  final String destinationStopId;
  final String? boardingStopId;
  final int destinationIndex;
  final int boardingIndex;
  final double passedStopToleranceMeters;
  final Shape? _shape;
  final List<double?> _stopDistances;

  late final int _initialFurthestIndex;
  late int _furthestIndex;
  double? _lastDistanceAlong;
  bool _hasAlerted = false;

  int get furthestIndex => _furthestIndex;
  int get initialFurthestIndex => _initialFurthestIndex;

  /// Parada que la persona está por alcanzar (o la de bajada).
  Stop? get nextStop {
    if (destinationIndex <= 0) return null;
    final index = math.min(_furthestIndex + 1, destinationIndex);
    return stops[index];
  }

  void markAlightAlertSent() => _hasAlerted = true;

  ActiveTripProgress update(
    double latitude,
    double longitude, {
    double? accuracyMeters,
    BusPosition? busPosition,
    bool busPositionConfirmed = false,
  }) {
    if (destinationIndex <= 0) {
      return const ActiveTripProgress(
        stopsRemaining: 0,
        distanceToDestinationMeters: double.infinity,
        shouldAlert: false,
      );
    }

    final accuracy = accuracyMeters != null && accuracyMeters.isFinite
        ? accuracyMeters.clamp(0.0, 200.0)
        : 30.0;
    var fixLatitude = latitude;
    var fixLongitude = longitude;

    // Si el bus detectado está pegado a la persona, usamos su GPS: suele ser
    // más estable que el del teléfono dentro del vehículo.
    if (busPosition != null) {
      final busDistance = _distanceMeters(
        latitude,
        longitude,
        busPosition.latitude,
        busPosition.longitude,
      );
      if (busPositionConfirmed ||
          busDistance <= math.max(120, accuracy * 2 + 30)) {
        fixLatitude = busPosition.latitude;
        fixLongitude = busPosition.longitude;
      }
    }

    final shape = _shape;
    if (shape != null) {
      final projection = _projectPoint(
        fixLatitude,
        fixLongitude,
        shape,
        stops.first.latitude,
        minDistanceAlong: _lastDistanceAlong == null
            ? 0
            : math.max(0, _lastDistanceAlong! - 80),
      );
      final maxShapeOffset = math.min(400, math.max(150, accuracy * 2 + 60));
      if (projection != null &&
          projection.distanceFromShape <= maxShapeOffset) {
        final along = math.max(
          _lastDistanceAlong ?? 0,
          projection.distanceAlong,
        );
        _lastDistanceAlong = along;
        final tolerance = passedStopToleranceMeters + math.min(accuracy, 30);
        var advanced = 0;
        for (
          var index = _furthestIndex + 1;
          index <= destinationIndex;
          index++
        ) {
          final stopDistance = _stopDistances[index];
          if (stopDistance == null) continue;
          if (stopDistance > along + tolerance) break;
          _furthestIndex = index;
          advanced++;
          if (advanced >= _maxStopsPerAdvance) break;
        }
      }
    }

    // Respaldo por proximidad: sirve sin trazado y también corrige pequeños
    // desfases entre el shape y la ubicación real de la parada.
    if (_furthestIndex < destinationIndex) {
      final radius = (accuracy * 1.8).clamp(80.0, 260.0);
      for (var index = _furthestIndex + 1; index <= destinationIndex; index++) {
        final stop = stops[index];
        final distance = _distanceMeters(
          fixLatitude,
          fixLongitude,
          stop.latitude,
          stop.longitude,
        );
        if (distance <= radius) {
          _furthestIndex = index;
          break;
        }
      }
    }

    final destination = stops[destinationIndex];
    final destinationDistance = _distanceMeters(
      fixLatitude,
      fixLongitude,
      destination.latitude,
      destination.longitude,
    );
    final remaining = math.max(0, destinationIndex - _furthestIndex);
    final hasAdvanced = _furthestIndex > _initialFurthestIndex;
    final shouldAlert =
        !_hasAlerted &&
        (destinationDistance <= 300 || (hasAdvanced && remaining <= 2));
    if (shouldAlert) _hasAlerted = true;

    final totalStops = destinationIndex - _initialFurthestIndex;
    final progress = totalStops <= 0
        ? 1.0
        : ((_furthestIndex - _initialFurthestIndex) / totalStops).clamp(
            0.0,
            1.0,
          );
    return ActiveTripProgress(
      stopsRemaining: remaining,
      distanceToDestinationMeters: destinationDistance,
      shouldAlert: shouldAlert,
      nextStopName: nextStop?.name,
      progress: progress,
    );
  }

  static List<double?> _projectStops(List<Stop> stops, Shape? shape) {
    if (shape == null || shape.points.length < 2) {
      return List<double?>.filled(stops.length, null, growable: false);
    }
    final result = <double?>[];
    var previousDistance = 0.0;
    for (final stop in stops) {
      final projection = _projectPoint(
        stop.latitude,
        stop.longitude,
        shape,
        stops.first.latitude,
        minDistanceAlong: math.max(0, previousDistance - 100),
      );
      if (projection == null ||
          projection.distanceFromShape > 350 ||
          projection.distanceAlong + 100 < previousDistance) {
        result.add(null);
        continue;
      }
      final distance = math.max(previousDistance, projection.distanceAlong);
      result.add(distance);
      previousDistance = distance;
    }
    return List<double?>.unmodifiable(result);
  }

  static _ShapeProjection? _projectPoint(
    double latitude,
    double longitude,
    Shape shape,
    double referenceLatitude, {
    double minDistanceAlong = 0,
  }) {
    if (shape.points.length < 2) return null;
    const metersPerLatitudeDegree = 111132.92;
    final metersPerLongitudeDegree =
        111412.84 * math.cos(referenceLatitude * math.pi / 180);
    final pointX = longitude * metersPerLongitudeDegree;
    final pointY = latitude * metersPerLatitudeDegree;
    var distanceAlong = 0.0;
    var bestDistance = double.infinity;
    var bestDistanceAlong = 0.0;

    for (var index = 0; index < shape.points.length - 1; index++) {
      final start = shape.points[index];
      final end = shape.points[index + 1];
      final startX = start.longitude * metersPerLongitudeDegree;
      final startY = start.latitude * metersPerLatitudeDegree;
      final deltaX =
          (end.longitude - start.longitude) * metersPerLongitudeDegree;
      final deltaY = (end.latitude - start.latitude) * metersPerLatitudeDegree;
      final segmentLengthSquared = deltaX * deltaX + deltaY * deltaY;
      final segmentLength = math.sqrt(segmentLengthSquared);
      final fraction = segmentLengthSquared == 0
          ? 0.0
          : (((pointX - startX) * deltaX + (pointY - startY) * deltaY) /
                    segmentLengthSquared)
                .clamp(0.0, 1.0)
                .toDouble();
      final projectedX = startX + fraction * deltaX;
      final projectedY = startY + fraction * deltaY;
      final candidateDistanceAlong = distanceAlong + fraction * segmentLength;
      distanceAlong += segmentLength;
      if (candidateDistanceAlong < minDistanceAlong) continue;
      final distance = math.sqrt(
        math.pow(pointX - projectedX, 2) + math.pow(pointY - projectedY, 2),
      );
      if (distance < bestDistance) {
        bestDistance = distance;
        bestDistanceAlong = candidateDistanceAlong;
      }
    }

    if (!bestDistance.isFinite) return null;
    return _ShapeProjection(bestDistance, bestDistanceAlong);
  }

  static double _distanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return 2 *
        6371000 *
        math.asin(
          math.sqrt(
            math.pow(math.sin((lat2 - lat1) * math.pi / 360), 2) +
                math.cos(lat1 * math.pi / 180) *
                    math.cos(lat2 * math.pi / 180) *
                    math.pow(math.sin((lon2 - lon1) * math.pi / 360), 2),
          ),
        );
  }
}

class _ShapeProjection {
  const _ShapeProjection(this.distanceFromShape, this.distanceAlong);

  final double distanceFromShape;
  final double distanceAlong;
}
