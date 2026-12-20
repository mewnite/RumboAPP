import 'package:flutter_test/flutter_test.dart';
import 'package:rumbo/features/stops_and_lines/domain/transit_models.dart';
import 'package:rumbo/features/trip_detail/domain/bus_ride_matcher.dart';

BusPosition _bus({
  required int busCode,
  required String line,
  required int variantId,
  required double latitude,
  required double longitude,
  required DateTime receivedAt,
}) => BusPosition(
  sourceId: busCode,
  companyCode: 1,
  busCode: busCode,
  variantId: variantId,
  lineLabel: line,
  sublineDescription: '',
  destinationCode: '',
  destinationName: '',
  lineTypeCode: 1,
  lineTypeName: '',
  subsystemCode: 1,
  subsystemName: '',
  latitude: latitude,
  longitude: longitude,
  speedKmh: 20,
  receivedAt: receivedAt,
);

void main() {
  final now = DateTime.utc(2026, 12, 11, 12);

  test('matches the nearest fresh bus of the same line and variant', () {
    final positions = [
      _bus(
        busCode: 10,
        line: '163',
        variantId: 4309,
        latitude: -34.9005,
        longitude: -56.2005,
        receivedAt: now.subtract(const Duration(seconds: 5)),
      ),
      _bus(
        busCode: 20,
        line: '163',
        variantId: 4309,
        latitude: -34.9001,
        longitude: -56.2001,
        receivedAt: now.subtract(const Duration(seconds: 10)),
      ),
      _bus(
        busCode: 30,
        line: '163',
        variantId: 9999,
        latitude: -34.90001,
        longitude: -56.20001,
        receivedAt: now,
      ),
      _bus(
        busCode: 40,
        line: '103',
        variantId: 4309,
        latitude: -34.90002,
        longitude: -56.20002,
        receivedAt: now,
      ),
    ];

    final match = matchRideBus(
      positions: positions,
      lineLabel: ' 163 ',
      externalVariantId: 4309,
      latitude: -34.9,
      longitude: -56.2,
      accuracyMeters: 15,
      now: now,
    );

    expect(match, isNotNull);
    expect(match!.position.busCode, 20);
    expect(match.distanceMeters, lessThan(60));
  });

  test('returns nearby candidates ordered by distance for confirmation', () {
    final positions = [
      _bus(
        busCode: 20,
        line: '163',
        variantId: 4309,
        latitude: -34.9005,
        longitude: -56.2005,
        receivedAt: now,
      ),
      _bus(
        busCode: 10,
        line: '163',
        variantId: 4309,
        latitude: -34.9001,
        longitude: -56.2001,
        receivedAt: now,
      ),
    ];

    final matches = matchRideBusCandidates(
      positions: positions,
      lineLabel: '163',
      externalVariantId: 4309,
      latitude: -34.9,
      longitude: -56.2,
      accuracyMeters: 15,
      now: now,
    );

    expect(matches.map((match) => match.position.busCode), [10, 20]);
  });

  test('keeps locating a confirmed bus by its id without a phone GPS fix', () {
    final bus = _bus(
      busCode: 10,
      line: '163',
      variantId: 4309,
      latitude: -34.92,
      longitude: -56.22,
      receivedAt: now,
    );

    final tracked = matchRideBusBySourceId(
      positions: [bus],
      lineLabel: '163',
      externalVariantId: 4309,
      sourceId: bus.sourceId,
      now: now,
    );

    expect(tracked, same(bus));
  });

  test('ignores stale reports and buses that are too far away', () {
    final positions = [
      _bus(
        busCode: 10,
        line: '163',
        variantId: 4309,
        latitude: -34.9,
        longitude: -56.2,
        receivedAt: now.subtract(const Duration(minutes: 5)),
      ),
      _bus(
        busCode: 20,
        line: '163',
        variantId: 4309,
        latitude: -34.92,
        longitude: -56.2,
        receivedAt: now,
      ),
    ];

    final match = matchRideBus(
      positions: positions,
      lineLabel: '163',
      externalVariantId: 4309,
      latitude: -34.9,
      longitude: -56.2,
      accuracyMeters: 15,
      now: now,
    );

    expect(match, isNull);
  });

  test('accepts a wider radius when the phone reports low accuracy', () {
    final positions = [
      _bus(
        busCode: 10,
        line: '163',
        variantId: 4309,
        latitude: -34.9015,
        longitude: -56.2,
        receivedAt: now,
      ),
    ];

    final tight = matchRideBus(
      positions: positions,
      lineLabel: '163',
      externalVariantId: 4309,
      latitude: -34.9,
      longitude: -56.2,
      accuracyMeters: 10,
      now: now,
    );
    final loose = matchRideBus(
      positions: positions,
      lineLabel: '163',
      externalVariantId: 4309,
      latitude: -34.9,
      longitude: -56.2,
      accuracyMeters: 180,
      now: now,
    );

    expect(tight, isNull);
    expect(loose, isNotNull);
    expect(loose!.position.busCode, 10);
  });

  test('matches by line when the external variant id is unknown', () {
    final positions = [
      _bus(
        busCode: 10,
        line: '163',
        variantId: 4309,
        latitude: -34.9,
        longitude: -56.2,
        receivedAt: now,
      ),
    ];

    final match = matchRideBus(
      positions: positions,
      lineLabel: '163',
      externalVariantId: null,
      latitude: -34.9,
      longitude: -56.2,
      accuracyMeters: 15,
      now: now,
    );

    expect(match, isNotNull);
  });
}
