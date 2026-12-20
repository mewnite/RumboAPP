import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rumbo/features/map/domain/location_repository.dart';
import 'package:rumbo/features/map/presentation/map_location_controller.dart';
import 'package:rumbo/features/stops_and_lines/data/fake_realtime_bus_source.dart';
import 'package:rumbo/features/stops_and_lines/domain/transit_models.dart';
import 'package:rumbo/features/trip_detail/data/active_trip_notifications.dart';
import 'package:rumbo/features/trip_detail/data/active_trip_storage.dart';
import 'package:rumbo/features/trip_detail/presentation/active_trip_controller.dart';

class _StreamingLocationRepository implements LocationRepository {
  final StreamController<DeviceLocation> locations = StreamController();

  @override
  Future<bool> isLocationServiceEnabled() async => true;
  @override
  Future<LocationPermissionStatus> checkPermission() async =>
      LocationPermissionStatus.granted;
  @override
  Future<LocationPermissionStatus> requestPermission() async =>
      LocationPermissionStatus.granted;
  @override
  Future<bool> hasBackgroundPermission() async => true;
  @override
  Future<bool> requestBackgroundPermission() async => true;
  @override
  Future<DeviceLocation> getCurrentLocation() async => const DeviceLocation(
    latitude: -34.9,
    longitude: -56.2,
    accuracyMeters: 5,
  );
  @override
  Stream<DeviceLocation> watchActiveTripLocation({
    required String notificationTitle,
    required String notificationText,
  }) => locations.stream;
  @override
  Future<bool> openAppSettings() async => true;
  @override
  Future<bool> openLocationSettings() async => true;
}

class _RecordingNotifications implements ActiveTripNotifications {
  final List<(String, String)> progress = [];
  final List<(String, String)> alerts = [];
  int cancelCount = 0;

  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> showProgress(String title, String body) async =>
      progress.add((title, body));
  @override
  Future<void> showAlightAlert(String title, String body) async =>
      alerts.add((title, body));
  @override
  Future<void> cancel() async => cancelCount++;
}

class _MemoryActiveTripStorage implements ActiveTripStorage {
  ActiveTripSnapshot? snapshot;

  @override
  Future<ActiveTripSnapshot?> read() async => snapshot;

  @override
  Future<void> write(ActiveTripSnapshot value) async => snapshot = value;

  @override
  Future<void> clear() async => snapshot = null;
}

BusPosition _testBus({
  required int busCode,
  required double longitude,
  required DateTime receivedAt,
}) => BusPosition(
  sourceId: 'bus:10:$busCode',
  companyCode: 10,
  busCode: busCode,
  variantId: 4309,
  lineLabel: '163',
  sublineDescription: '',
  destinationCode: '',
  destinationName: 'Centro',
  lineTypeCode: 1,
  lineTypeName: 'Ómnibus',
  subsystemCode: 1,
  subsystemName: 'STM',
  latitude: -34.9,
  longitude: longitude,
  speedKmh: 18,
  receivedAt: receivedAt,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses the matched bus GPS to advance remaining stops', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final locations = _StreamingLocationRepository();
    final notifications = _RecordingNotifications();
    final storage = _MemoryActiveTripStorage();
    final source = FakeRealtimeBusSource(
      RealtimeSnapshot(
        positions: [
          _testBus(busCode: 42, longitude: -56.199, receivedAt: DateTime.now()),
        ],
        discardedCount: 0,
        discardReasons: const {},
      ),
    );
    final container = ProviderContainer(
      overrides: [
        locationRepositoryProvider.overrideWithValue(locations),
        activeTripNotificationsProvider.overrideWithValue(notifications),
        activeTripStorageProvider.overrideWithValue(storage),
        activeTripBusSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(locations.locations.close);

    const stops = [
      Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.200),
      Stop(id: 'b', name: 'Una antes', latitude: -34.9, longitude: -56.199),
      Stop(id: 'c', name: 'Dos antes', latitude: -34.9, longitude: -56.198),
      Stop(id: 'd', name: 'Bajada', latitude: -34.9, longitude: -56.197),
    ];
    const shape = Shape(
      id: 'synthetic-active-trip',
      points: [
        ShapePoint(-34.9, -56.200, 0),
        ShapePoint(-34.9, -56.199, 1),
        ShapePoint(-34.9, -56.198, 2),
        ShapePoint(-34.9, -56.197, 3),
      ],
    );
    final notifier = container.read(activeTripControllerProvider.notifier);
    final result = await notifier.start(
      variantStops: stops,
      destinationStop: stops.last,
      boardingStopId: 'a',
      lineLabel: '163',
      externalVariantId: 4309,
      shape: shape,
      progressTitle: 'Viaje activo',
      progressBody: '{stops} paradas hasta {stop}',
      progressBodySingular: 'Queda 1 parada hasta {stop}',
      alertTitle: 'Próxima parada',
      alertBody: 'Bajar en {stop}',
      backgroundNotificationText: 'Seguimiento activo',
    );

    expect(result, ActiveTripStartResult.started);
    for (var attempt = 0; attempt < 5; attempt++) {
      await Future<void>.delayed(Duration.zero);
    }

    final state = container.read(activeTripControllerProvider);
    expect(state.busDetected, isTrue);
    expect(state.busCode, 42);
    expect(state.stopsRemaining, 2);
    expect(state.nextStopName, 'Dos antes');
    expect(storage.snapshot?.stopsRemaining, 2);

    await notifier.stop();
  });

  test('asks which nearby bus the person boarded before tracking it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final locations = _StreamingLocationRepository();
    final notifications = _RecordingNotifications();
    final storage = _MemoryActiveTripStorage();
    final now = DateTime.now();
    final source = FakeRealtimeBusSource(
      RealtimeSnapshot(
        positions: [
          _testBus(busCode: 42, longitude: -56.199, receivedAt: now),
          _testBus(busCode: 43, longitude: -56.1992, receivedAt: now),
        ],
        discardedCount: 0,
        discardReasons: const {},
      ),
    );
    final container = ProviderContainer(
      overrides: [
        locationRepositoryProvider.overrideWithValue(locations),
        activeTripNotificationsProvider.overrideWithValue(notifications),
        activeTripStorageProvider.overrideWithValue(storage),
        activeTripBusSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(locations.locations.close);

    const stops = [
      Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.200),
      Stop(id: 'b', name: 'Una antes', latitude: -34.9, longitude: -56.199),
      Stop(id: 'c', name: 'Dos antes', latitude: -34.9, longitude: -56.198),
      Stop(id: 'd', name: 'Bajada', latitude: -34.9, longitude: -56.197),
    ];
    const shape = Shape(
      id: 'synthetic-active-trip',
      points: [
        ShapePoint(-34.9, -56.200, 0),
        ShapePoint(-34.9, -56.199, 1),
        ShapePoint(-34.9, -56.198, 2),
        ShapePoint(-34.9, -56.197, 3),
      ],
    );
    final notifier = container.read(activeTripControllerProvider.notifier);
    final result = await notifier.start(
      variantStops: stops,
      destinationStop: stops.last,
      boardingStopId: 'a',
      lineLabel: '163',
      externalVariantId: 4309,
      shape: shape,
      progressTitle: 'Viaje activo',
      progressBody: '{stops} paradas hasta {stop}',
      progressBodySingular: 'Queda 1 parada hasta {stop}',
      alertTitle: 'Próxima parada',
      alertBody: 'Bajar en {stop}',
      backgroundNotificationText: 'Seguimiento activo',
    );
    expect(result, ActiveTripStartResult.started);

    for (var attempt = 0; attempt < 5; attempt++) {
      await Future<void>.delayed(Duration.zero);
    }

    var state = container.read(activeTripControllerProvider);
    expect(state.busDetected, isFalse);
    expect(state.busCandidates.map((bus) => bus.busCode), [43, 42]);
    expect(state.stopsRemaining, 3);

    await notifier.selectBus(state.busCandidates.first);
    state = container.read(activeTripControllerProvider);
    expect(state.busDetected, isTrue);
    expect(state.busCandidates, isEmpty);
    expect(state.busCode, 43);
    expect(state.stopsRemaining, 2);

    await notifier.stop();
  });

  test('starts local background tracking and stops it with the trip', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final locations = _StreamingLocationRepository();
    final notifications = _RecordingNotifications();
    final storage = _MemoryActiveTripStorage();
    final container = ProviderContainer(
      overrides: [
        locationRepositoryProvider.overrideWithValue(locations),
        activeTripNotificationsProvider.overrideWithValue(notifications),
        activeTripStorageProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(locations.locations.close);

    const stops = [
      Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.20),
      Stop(id: 'b', name: 'Una antes', latitude: -34.9, longitude: -56.19),
      Stop(id: 'c', name: 'Dos antes', latitude: -34.9, longitude: -56.18),
      Stop(id: 'd', name: 'Bajada', latitude: -34.9, longitude: -56.17),
    ];
    final notifier = container.read(activeTripControllerProvider.notifier);
    final result = await notifier.start(
      variantStops: stops,
      destinationStop: stops.last,
      progressTitle: 'Viaje activo',
      progressBody: '{stops} paradas hasta {stop}',
      progressBodySingular: 'Queda 1 parada hasta {stop}',
      alertTitle: 'Próxima parada',
      alertBody: 'Bajar en {stop}',
      backgroundNotificationText: 'Seguimiento activo',
    );

    expect(result, ActiveTripStartResult.started);
    expect(notifications.progress.single.$2, '3 paradas hasta Bajada');
    expect(storage.snapshot?.stopsRemaining, 3);
    locations.locations.add(
      const DeviceLocation(
        latitude: -34.9,
        longitude: -56.18,
        accuracyMeters: 8,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(activeTripControllerProvider).isActive, isTrue);
    expect(notifications.progress.last.$2, 'Queda 1 parada hasta Bajada');
    expect(notifications.alerts.single.$2, 'Bajar en Bajada');
    expect(storage.snapshot?.stopsRemaining, 1);

    locations.locations.add(
      const DeviceLocation(
        latitude: -34.9,
        longitude: -56.17,
        accuracyMeters: 8,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(storage.snapshot?.stopsRemaining, 0);
    expect(notifications.progress.last.$2, 'Bajar en Bajada');

    await notifier.stop();
    expect(container.read(activeTripControllerProvider).isActive, isFalse);
    expect(notifications.cancelCount, 1);
    expect(storage.snapshot, isNull);
  });

  test(
    'restores the same route and progress after the controller is recreated',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const stops = [
        Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.20),
        Stop(id: 'b', name: 'Una antes', latitude: -34.9, longitude: -56.19),
        Stop(id: 'c', name: 'Destino', latitude: -34.9, longitude: -56.18),
      ];
      final storage = _MemoryActiveTripStorage()
        ..snapshot = ActiveTripSnapshot(
          variantStops: stops,
          destinationStopId: 'c',
          targetStopName: 'Destino',
          stopsRemaining: 1,
          progressTitle: 'Viaje activo',
          progressBody: '{stops} paradas hasta {stop}',
          progressBodySingular: 'Queda 1 parada hasta {stop}',
          alertTitle: 'Próxima parada',
          alertBody: 'Bajar en {stop}',
          backgroundNotificationText: 'Seguimiento activo',
        );
      final locations = _StreamingLocationRepository();
      final notifications = _RecordingNotifications();
      final container = ProviderContainer(
        overrides: [
          locationRepositoryProvider.overrideWithValue(locations),
          activeTripNotificationsProvider.overrideWithValue(notifications),
          activeTripStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(locations.locations.close);

      final notifier = container.read(activeTripControllerProvider.notifier);
      await notifier.ready;
      final restored = container.read(activeTripControllerProvider);
      expect(restored.isActive, isTrue);
      expect(restored.isTracking, isTrue);
      expect(restored.targetStopName, 'Destino');
      expect(restored.stopsRemaining, 1);
      expect(notifications.progress.single.$2, 'Queda 1 parada hasta Destino');

      await notifier.stop();
      expect(storage.snapshot, isNull);
    },
  );

  test(
    'continues with the next ride when a transfer stop is reached',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const firstRideStops = [
        Stop(id: 'a', name: 'Subida', latitude: -34.9, longitude: -56.20),
        Stop(id: 'b', name: 'Transbordo', latitude: -34.9, longitude: -56.19),
      ];
      const secondRideStops = [
        Stop(id: 'b', name: 'Transbordo', latitude: -34.9, longitude: -56.19),
        Stop(id: 'c', name: 'Destino', latitude: -34.9, longitude: -56.18),
      ];
      final locations = _StreamingLocationRepository();
      final notifications = _RecordingNotifications();
      final storage = _MemoryActiveTripStorage();
      final container = ProviderContainer(
        overrides: [
          locationRepositoryProvider.overrideWithValue(locations),
          activeTripNotificationsProvider.overrideWithValue(notifications),
          activeTripStorageProvider.overrideWithValue(storage),
          activeTripBusSourceProvider.overrideWithValue(null),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(locations.locations.close);

      final notifier = container.read(activeTripControllerProvider.notifier);
      final result = await notifier.start(
        variantStops: firstRideStops,
        destinationStop: firstRideStops.last,
        rides: const [
          ActiveTripRide(
            variantStops: firstRideStops,
            destinationStopId: 'b',
            targetStopName: 'Transbordo',
            boardingStopId: 'a',
            lineLabel: '163',
            externalVariantId: 4309,
          ),
          ActiveTripRide(
            variantStops: secondRideStops,
            destinationStopId: 'c',
            targetStopName: 'Destino',
            boardingStopId: 'b',
            lineLabel: '103',
            externalVariantId: 1234,
          ),
        ],
        progressTitle: 'Viaje activo',
        progressBody: '{stops} paradas hasta {stop}',
        progressBodySingular: 'Queda 1 parada hasta {stop}',
        alertTitle: 'Próxima parada',
        alertBody: 'Bajar en {stop}',
        backgroundNotificationText: 'Seguimiento activo',
      );

      expect(result, ActiveTripStartResult.started);
      expect(
        container.read(activeTripControllerProvider).targetStopName,
        'Transbordo',
      );
      expect(container.read(activeTripControllerProvider).stopsRemaining, 1);

      locations.locations.add(
        const DeviceLocation(
          latitude: -34.9,
          longitude: -56.19,
          accuracyMeters: 8,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(activeTripControllerProvider);
      expect(state.targetStopName, 'Destino');
      expect(state.stopsRemaining, 1);
      expect(state.busLine, isNull);
      expect(notifications.progress.last.$2, 'Queda 1 parada hasta Destino');
      expect(storage.snapshot?.targetStopName, 'Destino');
      expect(storage.snapshot?.pendingRides, isEmpty);

      await notifier.stop();
    },
  );
}
