import 'package:flutter_test/flutter_test.dart';
import 'package:rumbo/features/stops_and_lines/domain/transit_models.dart';
import 'package:rumbo/features/trip_detail/domain/active_trip_tracker.dart';

void main() {
  final stops = [
    const Stop(
      id: 's1',
      name: 'Primera',
      latitude: -34.900,
      longitude: -56.200,
    ),
    const Stop(
      id: 's2',
      name: 'Segunda',
      latitude: -34.900,
      longitude: -56.190,
    ),
    const Stop(
      id: 's3',
      name: 'Tercera',
      latitude: -34.900,
      longitude: -56.180,
    ),
    const Stop(id: 's4', name: 'Cuarta', latitude: -34.900, longitude: -56.170),
  ];

  test('alerts once two stops before the selected alighting stop', () {
    final tracker = ActiveTripTracker(stops: stops, destinationStopId: 's4');

    final before = tracker.update(-34.900, -56.200);
    expect(before.stopsRemaining, 3);
    expect(before.shouldAlert, isFalse);

    final approaching = tracker.update(-34.900, -56.180);
    expect(approaching.stopsRemaining, 1);
    expect(approaching.shouldAlert, isTrue);

    final repeated = tracker.update(-34.900, -56.170);
    expect(repeated.shouldAlert, isFalse);
  });

  test(
    'alerts within 300m even when the route stop sequence is unavailable',
    () {
      final shortRoute = [stops[0], stops[1]];
      final tracker = ActiveTripTracker(
        stops: shortRoute,
        destinationStopId: 's2',
      );

      final progress = tracker.update(-34.900, -56.188);

      expect(progress.distanceToDestinationMeters, lessThan(300));
      expect(progress.shouldAlert, isTrue);
    },
  );

  test('starts counting from the boarding stop, not the route start', () {
    final tracker = ActiveTripTracker(
      stops: stops,
      destinationStopId: 's4',
      boardingStopId: 's2',
    );

    final atRouteStart = tracker.update(-34.900, -56.200, accuracyMeters: 10);

    expect(atRouteStart.stopsRemaining, 2);
    expect(atRouteStart.progress, 0);
    expect(atRouteStart.nextStopName, 'Tercera');
  });

  test('projects the position onto the shape to advance between stops', () {
    final tracker = ActiveTripTracker(
      stops: stops,
      destinationStopId: 's4',
      boardingStopId: 's1',
      shape: _straightShape(),
    );

    // A mitad de camino entre la segunda y la tercera parada: está a más de
    // 250 m de ambas, así que solo la proyección sobre el trazado puede
    // detectar que la segunda parada ya quedó atrás.
    final progress = tracker.update(-34.900, -56.185, accuracyMeters: 15);

    expect(progress.stopsRemaining, 2);
    expect(progress.nextStopName, 'Tercera');
    expect(progress.progress, closeTo(1 / 3, 0.01));
  });

  test('never moves the counter backwards when GPS jumps', () {
    final tracker = ActiveTripTracker(
      stops: stops,
      destinationStopId: 's4',
      boardingStopId: 's1',
      shape: _straightShape(),
    );

    final forward = tracker.update(-34.900, -56.175, accuracyMeters: 15);
    expect(forward.stopsRemaining, 1);

    final backwards = tracker.update(-34.900, -56.200, accuracyMeters: 15);
    expect(backwards.stopsRemaining, 1);
  });

  test('uses the detected bus position while riding', () {
    final tracker = ActiveTripTracker(
      stops: stops,
      destinationStopId: 's4',
      boardingStopId: 's1',
      shape: _straightShape(),
    );
    final bus = BusPosition(
      sourceId: 584,
      companyCode: 1,
      busCode: 584,
      variantId: 4309,
      lineLabel: '163',
      sublineDescription: '',
      destinationCode: '',
      destinationName: '',
      lineTypeCode: 1,
      lineTypeName: '',
      subsystemCode: 1,
      subsystemName: '',
      latitude: -34.900,
      longitude: -56.185,
      speedKmh: 25,
      receivedAt: DateTime.utc(2026, 12, 11, 12),
    );

    final progress = tracker.update(
      -34.900,
      -56.186,
      accuracyMeters: 20,
      busPosition: bus,
    );

    expect(progress.stopsRemaining, 2);
  });

  test('continues from confirmed bus GPS when phone GPS is far away', () {
    final tracker = ActiveTripTracker(
      stops: stops,
      destinationStopId: 's4',
      boardingStopId: 's1',
      shape: _straightShape(),
    );
    final bus = BusPosition(
      sourceId: 584,
      companyCode: 1,
      busCode: 584,
      variantId: 4309,
      lineLabel: '163',
      sublineDescription: '',
      destinationCode: '',
      destinationName: '',
      lineTypeCode: 1,
      lineTypeName: '',
      subsystemCode: 1,
      subsystemName: '',
      latitude: -34.900,
      longitude: -56.180,
      speedKmh: 25,
      receivedAt: DateTime.utc(2026, 12, 11, 12),
    );

    final progress = tracker.update(
      -34.900,
      -56.200,
      accuracyMeters: 20,
      busPosition: bus,
      busPositionConfirmed: true,
    );

    expect(progress.stopsRemaining, 1);
    expect(progress.nextStopName, 'Cuarta');
  });
}

Shape _straightShape() {
  final points = <ShapePoint>[];
  for (var index = 0; index <= 30; index++) {
    points.add(ShapePoint(-34.900, -56.200 + index * 0.001, index));
  }
  return Shape(id: 'test-shape', points: List.unmodifiable(points));
}
