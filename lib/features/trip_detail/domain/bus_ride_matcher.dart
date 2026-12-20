import 'dart:math' as math;

import '../../stops_and_lines/domain/transit_models.dart';

/// Resultado de asociar la ubicación de la persona con un vehículo del STM.
class BusRideMatch {
  const BusRideMatch({required this.position, required this.distanceMeters});

  final BusPosition position;
  final double distanceMeters;
}

/// Busca el bus de la línea/variante indicada que está más cerca de la
/// persona y que reportó su posición recientemente.
///
/// La detección se hace completamente en el dispositivo: solo se comparan las
/// coordenadas locales con las posiciones públicas de los buses.
BusRideMatch? matchRideBus({
  required Iterable<BusPosition> positions,
  required String lineLabel,
  required int? externalVariantId,
  required double latitude,
  required double longitude,
  required double accuracyMeters,
  required DateTime now,
  Duration maxAge = const Duration(seconds: 90),
}) {
  final candidates = matchRideBusCandidates(
    positions: positions,
    lineLabel: lineLabel,
    externalVariantId: externalVariantId,
    latitude: latitude,
    longitude: longitude,
    accuracyMeters: accuracyMeters,
    now: now,
    maxAge: maxAge,
  );
  return candidates.isEmpty ? null : candidates.first;
}

/// Returns every fresh bus matching the selected line and variant, nearest
/// first, so the person can confirm when GPS alone cannot disambiguate them.
List<BusRideMatch> matchRideBusCandidates({
  required Iterable<BusPosition> positions,
  required String lineLabel,
  required int? externalVariantId,
  required double latitude,
  required double longitude,
  required double accuracyMeters,
  required DateTime now,
  Duration maxAge = const Duration(seconds: 90),
}) {
  final normalizedLine = _normalizeLine(lineLabel);
  if (normalizedLine.isEmpty) return const [];
  final accuracy = accuracyMeters.isFinite
      ? accuracyMeters.clamp(0.0, 200.0)
      : 50.0;
  final maxDistance = math.min(250.0, math.max(120.0, accuracy + 80.0));
  final matches = <BusRideMatch>[];
  for (final position in positions) {
    if (_normalizeLine(position.lineLabel) != normalizedLine) continue;
    if (externalVariantId != null && position.variantId != externalVariantId) {
      continue;
    }
    final age = now.difference(position.receivedAt);
    if (age.isNegative || age > maxAge) continue;
    final distance = _distanceMeters(
      latitude,
      longitude,
      position.latitude,
      position.longitude,
    );
    if (distance > maxDistance) continue;
    matches.add(BusRideMatch(position: position, distanceMeters: distance));
  }
  matches.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return List.unmodifiable(matches);
}

/// Continues following the already confirmed vehicle without requiring a new
/// phone GPS match on every refresh.
BusPosition? matchRideBusBySourceId({
  required Iterable<BusPosition> positions,
  required String lineLabel,
  required int? externalVariantId,
  required Object sourceId,
  required DateTime now,
  Duration maxAge = const Duration(seconds: 90),
}) {
  final normalizedLine = _normalizeLine(lineLabel);
  if (normalizedLine.isEmpty) return null;
  for (final position in positions) {
    if (position.sourceId != sourceId ||
        _normalizeLine(position.lineLabel) != normalizedLine ||
        (externalVariantId != null &&
            position.variantId != externalVariantId)) {
      continue;
    }
    final age = now.difference(position.receivedAt);
    if (!age.isNegative && age <= maxAge) return position;
  }
  return null;
}

String _normalizeLine(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

double _distanceMeters(double lat1, double lon1, double lat2, double lon2) {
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
