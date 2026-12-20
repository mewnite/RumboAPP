import 'package:flutter_test/flutter_test.dart';
import 'package:rumbo/features/stops_and_lines/data/gtfs_parser.dart';
import 'package:rumbo/features/stops_and_lines/data/in_memory_transit_repository.dart';
import 'package:rumbo/features/stops_and_lines/data/official_stop_arrival_mapper.dart';
import 'package:rumbo/features/stops_and_lines/domain/transit_models.dart';
import 'package:rumbo/features/stops_and_lines/domain/transit_repository.dart';

void main() {
  const stop = Stop(
    id: '3628',
    code: '3628',
    name: 'Parada de prueba',
    latitude: -34.9,
    longitude: -56.1,
  );
  const route = Route(id: 'route-163', shortName: '163');
  const variant = RouteVariant(
    id: 'variant-local',
    routeId: 'route-163',
    directionId: '0',
    destination: 'Pocitos',
    externalVariantId: 4309,
  );
  final now = DateTime(2026, 12, 5, 12);

  InMemoryTransitRepository repository({bool servesStop = true}) =>
      InMemoryTransitRepository(
        GtfsParseResult(
          stops: [stop],
          routes: const [route],
          variants: const [variant],
          trips: const [
            Trip(
              id: 'trip-1',
              routeId: 'route-163',
              serviceId: 'service-1',
              variantId: 'variant-local',
              patternId: 'pattern-1',
              startSecs: 3600,
            ),
          ],
          stopTimes: const [],
          stopTimeCount: 0,
          shapes: const [],
          calendars: const [],
          feedInfo: const FeedInfo(),
          warningCount: 0,
          warnings: const [],
          patterns: [
            TripPattern(
              id: 'pattern-1',
              stops: [
                TripPatternStop(
                  ordinal: 1,
                  stopId: servesStop ? stop.id : 'other-stop',
                  arrivalOffsetSecs: 0,
                  departureOffsetSecs: 0,
                ),
              ],
            ),
          ],
        ),
      );

  OfficialBusArrival official({
    int busId = 584,
    int variantId = 4309,
    String line = '163',
    int etaSeconds = 600,
    double? latitude = -34.9,
    double? longitude = -56.1,
  }) => OfficialBusArrival(
    busId: busId,
    lineVariantId: variantId,
    line: line,
    etaSeconds: etaSeconds,
    destination: 'Pocitos',
    latitude: latitude,
    longitude: longitude,
  );

  test(
    'maps an API GPS bus only when its variant serves the selected stop',
    () async {
      final arrivals = await mapOfficialStopArrivals(
        repository: repository(),
        stop: stop,
        routes: const [route],
        arrivals: [official()],
        now: now,
      );

      expect(arrivals, hasLength(1));
      expect(arrivals.single.isOfficialApi, isTrue);
      expect(arrivals.single.isLive, isTrue);
      expect(arrivals.single.servesSearchedStop, isTrue);
      expect(arrivals.single.busId, 584);
      expect(
        arrivals.single.departureTime,
        now.add(const Duration(minutes: 10)),
      );
    },
  );

  test(
    'rejects missing GPS, a different route variant, and unrelated stops',
    () async {
      final noGps = await mapOfficialStopArrivals(
        repository: repository(),
        stop: stop,
        routes: const [route],
        arrivals: [official(latitude: null, longitude: null)],
        now: now,
      );
      final otherVariant = await mapOfficialStopArrivals(
        repository: repository(),
        stop: stop,
        routes: const [route],
        arrivals: [official(variantId: 4308)],
        now: now,
      );
      final wrongStop = await mapOfficialStopArrivals(
        repository: repository(servesStop: false),
        stop: stop,
        routes: const [route],
        arrivals: [official()],
        now: now,
      );

      expect(noGps, isEmpty);
      expect(otherVariant, isEmpty);
      expect(wrongStop, isEmpty);
    },
  );

  test(
    'replaces matching scheduled rows and preserves later timetable buses',
    () {
      StopArrival arrival(Duration delay, {bool live = false, int? bus}) =>
          StopArrival(
            stopId: stop.id,
            routeId: route.id,
            routeLabel: route.shortName,
            destination: 'Pocitos',
            departureTime: now.add(delay),
            variantId: variant.id,
            isLive: live,
            busId: bus,
          );

      final merged = mergeStopArrivals(
        scheduledAndGps: [
          arrival(const Duration(minutes: 9)),
          arrival(const Duration(minutes: 20)),
          arrival(const Duration(minutes: 11), live: true, bus: 777),
          arrival(const Duration(minutes: 12), live: true, bus: 584),
        ],
        officialGps: [
          StopArrival(
            stopId: stop.id,
            routeId: route.id,
            routeLabel: route.shortName,
            destination: 'Pocitos',
            departureTime: now.add(const Duration(minutes: 10)),
            variantId: variant.id,
            isLive: true,
            isOfficialApi: true,
            servesSearchedStop: true,
            busId: 584,
          ),
        ],
      );

      expect(merged.map((arrival) => arrival.departureTime), [
        now.add(const Duration(minutes: 10)),
        now.add(const Duration(minutes: 11)),
        now.add(const Duration(minutes: 20)),
      ]);
      expect(merged.first.isOfficialApi, isTrue);
      expect(merged.last.isLive, isFalse);
    },
  );
}
