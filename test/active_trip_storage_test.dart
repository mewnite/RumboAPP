import 'package:flutter_test/flutter_test.dart';
import 'package:rumbo/features/stops_and_lines/domain/transit_models.dart';
import 'package:rumbo/features/trip_detail/data/active_trip_storage.dart';

void main() {
  test('round trips the selected stop sequence and remaining count', () {
    const snapshot = ActiveTripSnapshot(
      variantStops: [
        Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.2),
        Stop(id: 'b', name: 'Destino', latitude: -34.91, longitude: -56.21),
      ],
      destinationStopId: 'b',
      targetStopName: 'Destino',
      stopsRemaining: 1,
      progressTitle: 'Viaje activo',
      progressBody: '{stops} paradas hasta {stop}',
      progressBodySingular: 'Queda 1 parada hasta {stop}',
      alertTitle: 'Próxima parada',
      alertBody: 'Bajar en {stop}',
      backgroundNotificationText: 'Seguimiento activo',
    );

    final restored = ActiveTripSnapshot.fromJson(snapshot.toJson());

    expect(restored, isNotNull);
    expect(restored!.variantStops.map((stop) => stop.id), ['a', 'b']);
    expect(restored.destinationStopId, 'b');
    expect(restored.stopsRemaining, 1);
    expect(restored.variantStops.last.latitude, -34.91);
  });

  test('rejects incomplete or inconsistent saved route data', () {
    expect(ActiveTripSnapshot.fromJson({'stops': []}), isNull);
    expect(
      ActiveTripSnapshot.fromJson({
        ..._validSnapshot(),
        'destinationStopId': 'missing',
      }),
      isNull,
    );
    expect(
      ActiveTripSnapshot.fromJson({..._validSnapshot(), 'stopsRemaining': 5}),
      isNull,
    );
  });

  test('round trips boarding stop, line, variant, shape and pending rides', () {
    const shape = Shape(
      id: 'shape-4309',
      points: [ShapePoint(-34.9, -56.2, 0), ShapePoint(-34.9, -56.19, 1)],
    );
    const snapshot = ActiveTripSnapshot(
      variantStops: [
        Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.2),
        Stop(id: 'b', name: 'Transbordo', latitude: -34.9, longitude: -56.19),
      ],
      destinationStopId: 'b',
      targetStopName: 'Transbordo',
      stopsRemaining: 1,
      progressTitle: 'Viaje activo',
      progressBody: '{stops} paradas hasta {stop}',
      progressBodySingular: 'Queda 1 parada hasta {stop}',
      alertTitle: 'Próxima parada',
      alertBody: 'Bajar en {stop}',
      backgroundNotificationText: 'Seguimiento activo',
      boardingStopId: 'a',
      lineLabel: '163',
      externalVariantId: 4309,
      shape: shape,
      pendingRides: [
        ActiveTripRide(
          variantStops: [
            Stop(
              id: 'c',
              name: 'Segunda subida',
              latitude: -34.9,
              longitude: -56.18,
            ),
            Stop(
              id: 'd',
              name: 'Destino final',
              latitude: -34.9,
              longitude: -56.17,
            ),
          ],
          destinationStopId: 'd',
          targetStopName: 'Destino final',
          boardingStopId: 'c',
          lineLabel: '103',
          externalVariantId: 1234,
          shape: shape,
        ),
      ],
    );

    final restored = ActiveTripSnapshot.fromJson(snapshot.toJson());

    expect(restored, isNotNull);
    expect(restored!.boardingStopId, 'a');
    expect(restored.lineLabel, '163');
    expect(restored.externalVariantId, 4309);
    expect(restored.shape?.points.length, 2);
    expect(restored.pendingRides, hasLength(1));
    expect(restored.pendingRides.single.lineLabel, '103');
    expect(restored.pendingRides.single.boardingStopId, 'c');
  });

  test('advances to the next ride and clears the alight alert', () {
    const snapshot = ActiveTripSnapshot(
      variantStops: [
        Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.2),
        Stop(id: 'b', name: 'Transbordo', latitude: -34.9, longitude: -56.19),
      ],
      destinationStopId: 'b',
      targetStopName: 'Transbordo',
      stopsRemaining: 0,
      progressTitle: 'Viaje activo',
      progressBody: '{stops} paradas hasta {stop}',
      progressBodySingular: 'Queda 1 parada hasta {stop}',
      alertTitle: 'Próxima parada',
      alertBody: 'Bajar en {stop}',
      backgroundNotificationText: 'Seguimiento activo',
      isAlightAlertSent: true,
      pendingRides: [
        ActiveTripRide(
          variantStops: [
            Stop(
              id: 'c',
              name: 'Segunda subida',
              latitude: -34.9,
              longitude: -56.18,
            ),
            Stop(
              id: 'd',
              name: 'Destino final',
              latitude: -34.9,
              longitude: -56.17,
            ),
          ],
          destinationStopId: 'd',
          targetStopName: 'Destino final',
          boardingStopId: 'c',
          lineLabel: '103',
        ),
      ],
    );

    final next = snapshot.advanceToNextRide(stopsRemaining: 1);

    expect(next.targetStopName, 'Destino final');
    expect(next.destinationStopId, 'd');
    expect(next.lineLabel, '103');
    expect(next.isAlightAlertSent, isFalse);
    expect(next.pendingRides, isEmpty);
    expect(next.stopsRemaining, 1);
  });
}

Map<String, Object?> _validSnapshot() => const ActiveTripSnapshot(
  variantStops: [
    Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.2),
    Stop(id: 'b', name: 'Destino', latitude: -34.91, longitude: -56.21),
  ],
  destinationStopId: 'b',
  targetStopName: 'Destino',
  stopsRemaining: 1,
  progressTitle: 'Viaje activo',
  progressBody: '{stops} paradas hasta {stop}',
  progressBodySingular: 'Queda 1 parada hasta {stop}',
  alertTitle: 'Próxima parada',
  alertBody: 'Bajar en {stop}',
  backgroundNotificationText: 'Seguimiento activo',
).toJson();
