import 'dart:async';

import 'package:flutter/material.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/debug/performance_measurement.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/line_chip.dart';
import '../../../core/widgets/rumbo_components.dart';
import '../../../features/favorites/domain/favorite.dart';
import '../../../features/favorites/presentation/favorites_controller.dart';
import '../../../features/map/data/connectivity_provider.dart';
import '../../../features/map/presentation/live_buses_controller.dart';
import '../../../features/settings/presentation/privacy_preferences.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/official_stop_arrival_mapper.dart';
import '../data/transit_arrivals_source.dart';
import '../domain/transit_models.dart';
import 'transit_repository_provider.dart';

class StopDetailsData {
  const StopDetailsData({required this.routes, required this.arrivals});

  final List<Route> routes;
  final List<StopArrival> arrivals;
}

final stopDetailsProvider = FutureProvider.family<StopDetailsData, String>((
  ref,
  stopId,
) async {
  final measurement = PerformanceMeasurement.start('transit.stop_details');
  final repository = ref.watch(transitRepositoryProvider);
  final routes = await repository.routesForStop(stopId);
  // Recompute arrivals when fresh bus positions arrive while the stop sheet is open.
  // Scheduled GTFS departures remain estimates, not live data.
  final liveState = ref.watch(liveBusesControllerProvider);
  final liveEnabled = ref.watch(liveBusesEnabledProvider).asData?.value ?? true;
  final livePositions = !liveEnabled || liveState.lastUpdatedAt == null
      ? null
      : liveState.positions;
  final arrivals = await TransitArrivalsSource(
    repository,
    livePositions: livePositions,
  ).arrivalsForStop(stopId, DateTime.now(), limit: 8);
  final result = StopDetailsData(routes: routes, arrivals: arrivals);
  measurement.finish(
    details: 'routes=${routes.length} arrivals=${arrivals.length}',
  );
  return result;
});

class StopDetailsSheet extends ConsumerWidget {
  const StopDetailsSheet({
    required this.stop,
    required this.onHowToGetThere,
    this.onRouteSelected,
    super.key,
  });

  final Stop stop;
  final VoidCallback onHowToGetThere;
  final ValueChanged<Route>? onRouteSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(stopDetailsProvider(stop.id));
    final isOffline =
        ref.watch(networkAvailableProvider).asData?.value == false;
    final favorites =
        ref.watch(favoritesControllerProvider).asData?.value ??
        const <Favorite>[];
    Favorite? savedFavorite;
    for (final favorite in favorites) {
      if (favorite.type == FavoriteType.stop && favorite.id == stop.id) {
        savedFavorite = favorite;
        break;
      }
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RumboSheetHandle(label: stop.name),
              Text(stop.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                l10n.stopDetailCode(stop.code.isEmpty ? stop.id : stop.code),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (isOffline) ...[
                const SizedBox(height: 12),
                _StatusMessage(
                  icon: Symbols.wifi_off_rounded,
                  text: l10n.stopDetailOffline,
                ),
              ],
              const SizedBox(height: 20),
              Text(
                l10n.stopDetailRoutes,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              details.when(
                loading: () => const _DetailsLoading(),
                error: (error, _) => _DetailsError(
                  message: l10n.stopDetailError(error.toString()),
                  onRetry: () => ref.invalidate(stopDetailsProvider(stop.id)),
                ),
                data: (data) => data.routes.isEmpty
                    ? Text(l10n.mapStopNoRoutes)
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final route in data.routes)
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                minWidth: AppTokens.minimumTapTarget,
                                minHeight: AppTokens.minimumTapTarget,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: onRouteSelected == null
                                    ? null
                                    : () => onRouteSelected!(route),
                                child: Center(
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: LineChip(
                                    label: route.shortName.isEmpty
                                        ? route.id
                                        : route.shortName,
                                    backgroundColor: _routeColor(
                                      route,
                                      Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 20),
              details.when(
                loading: () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.stopDetailArrivals,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const _DetailsLoading(),
                  ],
                ),
                error: (error, _) => const SizedBox.shrink(),
                data: (data) => _StopArrivalsSection(
                  stop: stop,
                  routes: data.routes,
                  fallbackArrivals: data.arrivals,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    key: ValueKey('favorite-stop-${stop.id}'),
                    onPressed: () =>
                        unawaited(_toggleFavorite(ref, stop, savedFavorite)),
                    icon: Icon(
                      savedFavorite == null
                          ? Symbols.favorite_border_rounded
                          : Symbols.favorite_rounded,
                      fill: savedFavorite == null ? 0 : 1,
                    ),
                    label: Text(
                      savedFavorite == null
                          ? l10n.stopFavoriteSave
                          : l10n.stopFavoriteRemove,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: onHowToGetThere,
                    icon: const Icon(Symbols.directions_rounded),
                    label: Text(l10n.stopHowToGetThere),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StopArrivalsSection extends ConsumerStatefulWidget {
  const _StopArrivalsSection({
    required this.stop,
    required this.routes,
    required this.fallbackArrivals,
  });

  final Stop stop;
  final List<Route> routes;
  final List<StopArrival> fallbackArrivals;

  @override
  ConsumerState<_StopArrivalsSection> createState() =>
      _StopArrivalsSectionState();
}

class _StopArrivalsSectionState extends ConsumerState<_StopArrivalsSection> {
  static const _pollInterval = Duration(seconds: 30);

  Timer? _pollTimer;
  List<StopArrival> _officialGpsArrivals = const [];
  bool _loading = false;
  bool _apiUnavailable = false;
  bool _requestInFlight = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_refreshOfficialArrivals());
    });
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      unawaited(_refreshOfficialArrivals());
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _generation++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final liveEnabled =
        ref.watch(liveBusesEnabledProvider).asData?.value ?? true;
    ref.listen(liveBusesEnabledProvider, (previous, next) {
      if (next.asData?.value == false) {
        _clearOfficialArrivals();
      } else {
        unawaited(_refreshOfficialArrivals());
      }
    });
    ref.listen(networkAvailableProvider, (previous, next) {
      if (next.asData?.value == false) {
        _clearOfficialArrivals(markUnavailable: true);
      } else if (next.asData?.value == true) {
        unawaited(_refreshOfficialArrivals());
      }
    });

    final arrivals = mergeStopArrivals(
      scheduledAndGps: widget.fallbackArrivals,
      officialGps: liveEnabled ? _officialGpsArrivals : const [],
    );
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.stopDetailArrivals,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: const ValueKey('stop-arrival-refresh'),
              tooltip: l10n.actionRetry,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: _requestInFlight
                  ? null
                  : () => unawaited(_refreshOfficialArrivals()),
              icon: _requestInFlight
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.refresh_rounded),
            ),
          ],
        ),
        Text(
          l10n.stopArrivalGpsLegend,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (_loading && liveEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.stopArrivalApiLoading,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (_apiUnavailable && liveEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.stopArrivalApiUnavailable,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (arrivals.isEmpty)
          Text(l10n.stopDetailNoService)
        else
          Column(
            children: [
              for (final arrival in arrivals)
                ArrivalRow(
                  lineLabel: arrival.routeLabel,
                  lineColor: theme.colorScheme.primary,
                  destination: arrival.destination,
                  arrivalLabel: _arrivalLabel(l10n, arrival),
                  statusIcon: arrival.isLive && arrival.servesSearchedStop
                      ? Symbols.verified_rounded
                      : null,
                  statusLabel: arrival.isLive && arrival.servesSearchedStop
                      ? l10n.stopArrivalGpsRouteMatched
                      : null,
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _refreshOfficialArrivals() async {
    if (_requestInFlight || !mounted) return;
    final liveEnabled =
        ref.read(liveBusesEnabledProvider).asData?.value ?? true;
    final online = ref.read(networkAvailableProvider).asData?.value;
    if (!liveEnabled || online == false || widget.routes.isEmpty) {
      _clearOfficialArrivals(markUnavailable: online == false);
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(widget.stop.id)) {
      _clearOfficialArrivals();
      return;
    }

    final lines = widget.routes
        .map((route) => route.shortName.isEmpty ? route.id : route.shortName)
        .where((line) => line.trim().isNotEmpty)
        .toSet();
    if (lines.isEmpty) return;

    _requestInFlight = true;
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _apiUnavailable = false;
    });
    final source = ref.read(officialUpcomingBusArrivalsSourceFactoryProvider)();
    try {
      final lastLiveUpdate = ref
          .read(liveBusesControllerProvider)
          .lastUpdatedAt;
      if (lastLiveUpdate != null) {
        final waitForProxySlot = lastLiveUpdate
            .add(const Duration(seconds: 10))
            .difference(DateTime.now());
        if (waitForProxySlot > Duration.zero) {
          await Future<void>.delayed(waitForProxySlot);
        }
      }
      if (!mounted || generation != _generation) return;

      final apiArrivals = await source.upcomingForStop(
        stopId: widget.stop.id,
        lines: lines,
        amountPerLine: 5,
      );
      final mapped = await mapOfficialStopArrivals(
        repository: ref.read(transitRepositoryProvider),
        stop: widget.stop,
        routes: widget.routes,
        arrivals: apiArrivals,
        now: DateTime.now(),
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _officialGpsArrivals = mapped;
        _apiUnavailable = false;
      });
    } on Exception {
      if (!mounted || generation != _generation) return;
      setState(() {
        _officialGpsArrivals = const [];
        _apiUnavailable = true;
      });
    } finally {
      source.close();
      if (generation == _generation) {
        _requestInFlight = false;
        if (mounted) setState(() => _loading = false);
      }
    }
  }

  void _clearOfficialArrivals({bool markUnavailable = false}) {
    _generation++;
    _requestInFlight = false;
    if (!mounted) return;
    setState(() {
      _officialGpsArrivals = const [];
      _loading = false;
      _apiUnavailable = markUnavailable;
    });
  }
}

String _arrivalLabel(AppLocalizations l10n, StopArrival arrival) {
  final seconds = arrival.departureTime.difference(DateTime.now()).inSeconds;
  final minutes = (seconds / 60).ceil().clamp(0, 999);
  if (arrival.isOfficialApi) {
    return l10n.stopArrivalApiGpsMinutes(minutes);
  }
  if (arrival.isLive) {
    final low = arrival.etaMinMinutes ?? minutes;
    final high = arrival.etaMaxMinutes ?? minutes;
    return low == high
        ? l10n.tripEtaGpsMinutes(low)
        : l10n.tripEtaGpsRange(low, high);
  }
  return l10n.tripEtaScheduledMinutes(minutes);
}

Future<void> _toggleFavorite(
  WidgetRef ref,
  Stop stop,
  Favorite? savedFavorite,
) async {
  final controller = ref.read(favoritesControllerProvider.notifier);
  if (savedFavorite != null) {
    await controller.remove(savedFavorite);
    return;
  }
  await controller.add(
    Favorite(
      id: stop.id,
      type: FavoriteType.stop,
      name: stop.name,
      latitude: stop.latitude,
      longitude: stop.longitude,
    ),
  );
}

class _DetailsLoading extends StatelessWidget {
  const _DetailsLoading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Align(
      alignment: Alignment.centerLeft,
      child: SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}

class _DetailsError extends StatelessWidget {
  const _DetailsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Symbols.refresh_rounded),
          label: Text(l10n.actionRetry),
        ),
      ],
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(text)),
    ],
  );
}

Color _routeColor(Route route, Color fallback) {
  final hex = route.color.replaceFirst('#', '');
  if (!RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(hex)) {
    return fallback;
  }
  return Color(int.parse('FF$hex', radix: 16));
}
