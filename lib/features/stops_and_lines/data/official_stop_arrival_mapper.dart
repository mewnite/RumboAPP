import '../domain/transit_models.dart';
import '../domain/transit_repository.dart';

Future<List<StopArrival>> mapOfficialStopArrivals({
  required TransitRepository repository,
  required Stop stop,
  required List<Route> routes,
  required List<OfficialBusArrival> arrivals,
  required DateTime now,
}) async {
  final routesByLine = <String, Route>{
    for (final route in routes)
      _normalizeLine(route.shortName.isEmpty ? route.id : route.shortName):
          route,
  };
  final mapped = <StopArrival>[];

  for (final arrival in arrivals) {
    if (arrival.latitude == null || arrival.longitude == null) continue;
    final route = routesByLine[_normalizeLine(arrival.line)];
    if (route == null) continue;

    final variant = await repository.variantByExternalId(arrival.lineVariantId);
    if (variant == null || variant.routeId != route.id) continue;
    final variantStops = await repository.stopsForVariant(variant.id);
    if (!variantStops.any((variantStop) => variantStop.id == stop.id)) {
      continue;
    }

    mapped.add(
      StopArrival(
        stopId: stop.id,
        routeId: route.id,
        routeLabel: route.shortName.isEmpty ? route.id : route.shortName,
        destination: arrival.destination.isEmpty
            ? variant.destination
            : arrival.destination,
        departureTime: now.add(Duration(seconds: arrival.etaSeconds)),
        variantId: variant.id,
        isLive: true,
        isOfficialApi: true,
        servesSearchedStop: true,
        busId: arrival.busId,
        externalVariantId: arrival.lineVariantId,
        etaMinMinutes: (arrival.etaSeconds / 60).ceil(),
        etaMaxMinutes: (arrival.etaSeconds / 60).ceil(),
      ),
    );
  }

  mapped.sort((first, second) {
    final byTime = first.departureTime.compareTo(second.departureTime);
    return byTime != 0 ? byTime : first.busId!.compareTo(second.busId!);
  });
  return mapped;
}

List<StopArrival> mergeStopArrivals({
  required List<StopArrival> scheduledAndGps,
  required List<StopArrival> officialGps,
  int limit = 8,
}) {
  final officialKeys = officialGps
      .map((arrival) => '${arrival.routeId}|${arrival.variantId}')
      .toSet();
  final scheduledToReplace = <String, int>{};
  for (final arrival in officialGps) {
    final key = '${arrival.routeId}|${arrival.variantId}';
    scheduledToReplace.update(key, (count) => count + 1, ifAbsent: () => 1);
  }
  final officialBusIds = officialGps.map((arrival) => arrival.busId).toSet();
  final merged =
      <StopArrival>[
        ...officialGps,
        ...scheduledAndGps.where((arrival) {
          final key = '${arrival.routeId}|${arrival.variantId}';
          if (arrival.busId != null && officialBusIds.contains(arrival.busId)) {
            return false;
          }
          if (!arrival.isLive && officialKeys.contains(key)) {
            final remaining = scheduledToReplace[key] ?? 0;
            if (remaining > 0) {
              scheduledToReplace[key] = remaining - 1;
              return false;
            }
          }
          return true;
        }),
      ]..sort(
        (first, second) => first.departureTime.compareTo(second.departureTime),
      );

  return merged.take(limit.clamp(1, 20)).toList(growable: false);
}

String _normalizeLine(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
