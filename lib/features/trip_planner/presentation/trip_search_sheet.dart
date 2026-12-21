import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart' hide Route;
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/widgets/line_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/rumbo_components.dart';
import '../../../features/search/domain/place_search_service.dart';
import '../../../features/search/domain/query_normalizer.dart';
import '../../../features/stops_and_lines/domain/transit_models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/planner_config.dart';
import '../domain/trip_planner.dart';

typedef StopSearch = Future<List<Stop>> Function(String query);
typedef PlaceSearch = Future<List<TripEndpoint>> Function(String query);
typedef PlanSearch = Future<List<TripPlan>> Function(
  TripEndpoint? origin,
  TripEndpoint destination,
  TripTiming timing,
  PlannerConfig config,
);
typedef TripPlanSelected = void Function(
  TripPlan plan,
  TripEndpoint? origin,
  TripEndpoint destination,
);
typedef DepartureTimePicker = Future<TimeOfDay?> Function(
  BuildContext context,
  TimeOfDay initialTime,
);

class TripSearchSheet extends StatefulWidget {
  const TripSearchSheet({
    required this.searchStops,
    required this.searchPlaces,
    required this.findPlans,
    required this.hasCurrentLocation,
    this.remotePlaceSearchEnabled = false,
    this.onRemotePlaceSearchConsentRequested,
    this.ensureCurrentLocation,
    this.onOpenLocationSettings,
    this.onCancelPlan,
    this.searchService,
    this.initialOrigin,
    this.initialDestination,
    this.onPlanSelected,
    this.onRouteSelected,
    this.departureTimePicker,
    this.now,
    this.initialConfig = const PlannerConfig(),
    super.key,
  });

  final StopSearch searchStops;
  final PlaceSearch searchPlaces;
  final PlanSearch findPlans;
  final bool hasCurrentLocation;
  final bool remotePlaceSearchEnabled;
  final Future<bool> Function()? onRemotePlaceSearchConsentRequested;
  final Future<TripEndpoint?> Function(BuildContext context)?
  ensureCurrentLocation;
  final Future<void> Function()? onOpenLocationSettings;
  final VoidCallback? onCancelPlan;
  final PlaceSearchService? searchService;
  final TripEndpoint? initialOrigin;
  final TripEndpoint? initialDestination;
  final TripPlanSelected? onPlanSelected;
  final ValueChanged<Route>? onRouteSelected;
  final DepartureTimePicker? departureTimePicker;
  final DateTime Function()? now;
  final PlannerConfig initialConfig;

  @override
  State<TripSearchSheet> createState() => _TripSearchSheetState();
}

class _TripSearchSheetState extends State<TripSearchSheet> {
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _originFocus = FocusNode();
  final _destinationFocus = FocusNode();
  Timer? _debounce;
  Completer<void>? _remoteAbort;
  int _searchGeneration = 0;
  int _planGeneration = 0;
  TripEndpoint? _origin;
  TripEndpoint? _destination;
  List<TripEndpoint> _suggestions = const [];
  List<TripPlan>? _plans;
  Object? _searchError;
  Object? _planError;
  bool _searching = false;
  bool _planning = false;
  bool _originUsesLocation = true;
  late bool _hasCurrentLocation;
  bool _requestingCurrentLocation = false;
  bool _locationRequestFailed = false;
  bool _searchOrigin = false;
  bool _showRemotePrivacy = false;
  late bool _remoteSearchEnabled;
  TripTimingMode _timingMode = TripTimingMode.departNow;
  late DateTime _timedDateTime;
  bool _tomorrow = false;
  TripTiming? _lastTiming;
  late PlannerConfig _config;
  TripPlanSort _sort = TripPlanSort.fastest;

  TextEditingController get _activeController =>
      _searchOrigin ? _originController : _destinationController;

  DateTime get _now => widget.now?.call() ?? DateTime.now();

  TripTiming get _timing => switch (_timingMode) {
    TripTimingMode.departNow => const TripTiming.departNow(),
    TripTimingMode.departAt => TripTiming.departAt(_timedDateTime),
    TripTimingMode.arriveBy => TripTiming.arriveBy(_timedDateTime),
  };

  bool get _isPast =>
      _timingMode != TripTimingMode.departNow && _timing.isPast(_now);

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
    _remoteSearchEnabled = widget.remotePlaceSearchEnabled;
    _hasCurrentLocation = widget.hasCurrentLocation;
    _timedDateTime = _nextTimeSlot(_now);
    _tomorrow = _isTomorrowDate(_timedDateTime);
    if (widget.initialOrigin != null) {
      _origin = widget.initialOrigin;
      _originController.text = widget.initialOrigin!.name;
      _originUsesLocation = false;
    }
    if (widget.initialDestination != null) {
      _destination = widget.initialDestination;
      _destinationController.text = widget.initialDestination!.name;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _cancelRemoteSearch();
    widget.onCancelPlan?.call();
    _originController.dispose();
    _destinationController.dispose();
    _originFocus.dispose();
    _destinationFocus.dispose();
    super.dispose();
  }

  void _search(String query) {
    _debounce?.cancel();
    _cancelRemoteSearch();
    _planGeneration++;
    widget.onCancelPlan?.call();
    final requestId = ++_searchGeneration;
    final normalizedQuery = query.trim();
    setState(() {
      _suggestions = const [];
      _searchError = null;
      _searching = normalizedQuery.length >= 2;
      _planning = false;
      _showRemotePrivacy = false;
      _plans = null;
    });
    if (normalizedQuery.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 200), () async {
      try {
        List<TripEndpoint> endpoints;
        if (widget.searchService != null) {
          final results = await widget.searchService!.searchLocal(
            query: normalizedQuery,
          );
          endpoints = results.map((result) => result.toTripEndpoint()).toList();
        } else {
          final stops = await widget.searchStops(normalizedQuery);
          endpoints = stops.map(TripEndpoint.fromStop).toList();
        }
        if (mounted &&
            requestId == _searchGeneration &&
            _activeController.text.trim() == normalizedQuery) {
          setState(() {
            _suggestions = endpoints;
            _searching = false;
          });
        }
        if (mounted &&
            normalizedQuery.length >= 3 &&
            requestId == _searchGeneration &&
            _remoteSearchEnabled) {
          await _searchOnline();
        }
      } on Exception catch (error) {
        if (mounted &&
            requestId == _searchGeneration &&
            _activeController.text.trim() == normalizedQuery) {
          setState(() {
            _searchError = error;
            _searching = false;
          });
        }
      }
    });
  }

  Future<void> _searchOnline() async {
    final query = _activeController.text.trim();
    if (query.length < 3) return;
    _cancelRemoteSearch();
    final requestId = ++_searchGeneration;
    _debounce?.cancel();

    if (!_remoteSearchEnabled) {
      final requestConsent = widget.onRemotePlaceSearchConsentRequested;
      if (requestConsent == null || !await requestConsent()) return;
      if (!mounted ||
          requestId != _searchGeneration ||
          _activeController.text.trim() != query) {
        return;
      }
      setState(() => _remoteSearchEnabled = true);
    }

    setState(() {
      _suggestions = const [];
      _searchError = null;
      _searching = true;
      _showRemotePrivacy = true;
    });
    final abort = Completer<void>();
    _remoteAbort = abort;
    try {
      final List<TripEndpoint> endpoints;
      if (widget.searchService != null) {
        final results = await widget.searchService!.search(
          query: query,
          allowRemote: true,
          remoteAbortTrigger: abort.future,
        );
        endpoints = results.map((result) => result.toTripEndpoint()).toList();
      } else {
        final stops = await widget.searchStops(query);
        final places = await widget.searchPlaces(query);
        endpoints = stops.map(TripEndpoint.fromStop).toList();
        final seen = endpoints.map(_endpointKey).toSet();
        endpoints.addAll(
          places.where((place) => seen.add(_endpointKey(place))),
        );
      }
      if (mounted &&
          requestId == _searchGeneration &&
          _activeController.text.trim() == query) {
        setState(() {
          _suggestions = endpoints;
          _searching = false;
        });
      }
    } on Exception catch (error) {
      if (mounted &&
          requestId == _searchGeneration &&
          _activeController.text.trim() == query) {
        setState(() {
          _searchError = error;
          _searching = false;
        });
      }
    } finally {
      if (identical(_remoteAbort, abort)) _remoteAbort = null;
    }
  }

  void _cancelRemoteSearch() {
    final abort = _remoteAbort;
    if (abort != null && !abort.isCompleted) abort.complete();
    _remoteAbort = null;
  }

  String _endpointKey(TripEndpoint endpoint) =>
      '${endpoint.latitude}:${endpoint.longitude}';

  String _endpointSubtitle(TripEndpoint endpoint, AppLocalizations l10n) {
    final category = switch (endpoint.category) {
      'address' => switch (endpoint.precision) {
        'exactDoorNumber' => l10n.searchExactAddress,
        'unconfirmedDoorNumber' => l10n.searchApproximateAddress,
        'streetSegment' => l10n.tripPlaceApproximate,
        _ => l10n.searchKindAddress,
      },
      'intersection' => switch (endpoint.precision) {
        'intersectionPoint' => l10n.searchConfirmedIntersection,
        'approximateIntersection' => l10n.searchApproximateIntersection,
        _ => l10n.searchKindIntersection,
      },
      'poi' => l10n.searchKindPoi,
      'neighborhood' => l10n.searchKindNeighborhood,
      'stop' => l10n.searchKindStop,
      'favorite' => l10n.searchKindFavorite,
      'recentSearch' => l10n.searchKindRecent,
      _ =>
        endpoint.isApproximate
            ? l10n.tripPlaceApproximate
            : l10n.tripPlaceResult,
    };
    final subtitle = endpoint.subtitle?.trim() ?? '';
    return subtitle.isEmpty ? category : '$category · $subtitle';
  }

  void _selectEndpoint(TripEndpoint endpoint) {
    _planGeneration++;
    widget.onCancelPlan?.call();
    setState(() {
      if (_searchOrigin) {
        _origin = endpoint;
        _originUsesLocation = false;
        _originController.text = endpoint.name;
      } else {
        _destination = endpoint;
        _destinationController.text = endpoint.name;
      }
      _suggestions = const [];
      _plans = null;
      _searchError = null;
    });
    FocusScope.of(context).unfocus();
  }

  DateTime _nextTimeSlot(DateTime now) {
    final minutes = (now.minute ~/ 10 + 1) * 10;
    return DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
    ).add(Duration(minutes: minutes));
  }

  bool _isTomorrowDate(DateTime value) {
    final now = _now;
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    return DateTime(value.year, value.month, value.day) == tomorrow;
  }

  void _clearResults() {
    _planGeneration++;
    widget.onCancelPlan?.call();
    _planning = false;
    _plans = null;
    _planError = null;
    _lastTiming = null;
  }

  void _selectTimingMode(TripTimingMode mode) {
    if (_timingMode == mode) return;
    setState(() {
      _timingMode = mode;
      if (mode != TripTimingMode.departNow && !_timedDateTime.isAfter(_now)) {
        _timedDateTime = _nextTimeSlot(_now);
      }
      _tomorrow = _isTomorrowDate(_timedDateTime);
      _clearResults();
    });
  }

  void _selectDay(bool tomorrow) {
    setState(() {
      final day = _now.add(Duration(days: tomorrow ? 1 : 0));
      _timedDateTime = DateTime(
        day.year,
        day.month,
        day.day,
        _timedDateTime.hour,
        _timedDateTime.minute,
      );
      _tomorrow = tomorrow;
      _clearResults();
    });
  }

  Future<bool> _pickDepartureTime() async {
    final l10n = AppLocalizations.of(context);
    final initialTime = TimeOfDay.fromDateTime(_timedDateTime);
    final selected =
        await (widget.departureTimePicker?.call(context, initialTime) ??
            showTimePicker(
              context: context,
              initialTime: initialTime,
              helpText: l10n.tripTimingLabel,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: true),
                child: child!,
              ),
            ));
    if (!mounted || selected == null) return false;
    setState(() {
      _timedDateTime = DateTime(
        _timedDateTime.year,
        _timedDateTime.month,
        _timedDateTime.day,
        selected.hour,
        selected.minute,
      );
      _clearResults();
    });
    return true;
  }

  String _departureTimeText(BuildContext context) => _clock(_timedDateTime);

  String _dayLabel(AppLocalizations l10n) {
    final now = _now;
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      _timedDateTime.year,
      _timedDateTime.month,
      _timedDateTime.day,
    );
    if (selected == today) return l10n.tripDayToday;
    if (selected == today.add(const Duration(days: 1))) {
      return l10n.tripDayTomorrow;
    }
    return MaterialLocalizations.of(context).formatMediumDate(_timedDateTime);
  }

  String _timingSummary(AppLocalizations l10n) {
    final time = _departureTimeText(context);
    return switch (_timingMode) {
      TripTimingMode.departNow => l10n.tripTimingSummaryNow,
      TripTimingMode.departAt => l10n.tripTimingSummaryDepart(
        _dayLabel(l10n),
        time,
      ),
      TripTimingMode.arriveBy => l10n.tripTimingSummaryArrive(
        _dayLabel(l10n),
        time,
      ),
    };
  }

  Future<void> _findPlans() async {
    developer.log('[performance] toque_buscar', name: 'Rumbo');
    final destination = _destination;
    if (destination == null ||
        (!_originUsesLocation && _origin == null) ||
        (_originUsesLocation && !_hasCurrentLocation)) {
      return;
    }
    final timing = _timing;
    if (timing.isPast(_now)) {
      setState(_clearResults);
      return;
    }
    widget.onCancelPlan?.call();
    final requestId = ++_planGeneration;
    setState(() {
      _lastTiming = timing;
      _planning = true;
      _planError = null;
      _plans = null;
    });
    try {
      final plans = await widget.findPlans(
        _originUsesLocation ? null : _origin,
        destination,
        timing,
        _config,
      );
      if (mounted && requestId == _planGeneration) {
        setState(() => _plans = plans);
      }
    } on Exception catch (error) {
      if (mounted && requestId == _planGeneration) {
        setState(() => _planError = error);
      }
    } finally {
      if (mounted && requestId == _planGeneration) {
        setState(() => _planning = false);
      }
    }
  }

  Future<void> _selectWalkingLimit(double meters) async {
    if (_config.maximumWalkingMeters == meters) return;
    final shouldRerun = _lastTiming != null;
    setState(() {
      _config = _config.copyWith(maximumWalkingMeters: meters);
      _plans = null;
      _planError = null;
    });
    if (shouldRerun) await _findPlans();
  }

  Future<void> _expandWalking() async {
    for (final meters in PlannerConfig.walkingOptionsMeters) {
      if (meters > _config.maximumWalkingMeters) {
        await _selectWalkingLimit(meters);
        return;
      }
    }
  }

  Future<void> _changeTimeFromEmptyState() async {
    if (_timingMode == TripTimingMode.departNow) {
      setState(() {
        _timingMode = TripTimingMode.departAt;
        if (!_timedDateTime.isAfter(_now)) {
          _timedDateTime = _nextTimeSlot(_now);
        }
        _tomorrow = _isTomorrowDate(_timedDateTime);
        _clearResults();
      });
    }
    final picked = await _pickDepartureTime();
    if (!picked || !mounted) return;
    final canPlan =
        _destination != null &&
        (_originUsesLocation ? _hasCurrentLocation : _origin != null);
    if (!canPlan || _timing.isPast(_now)) return;
    await _findPlans();
  }

  void _useLocation(TripEndpoint location) {
    _planGeneration++;
    widget.onCancelPlan?.call();
    setState(() {
      _originUsesLocation = false;
      _origin = location;
      _originController.text = location.name;
      _searchOrigin = false;
      _suggestions = const [];
      _plans = null;
      _locationRequestFailed = false;
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _selectCurrentLocation() async {
    if (_requestingCurrentLocation) return;

    final ensureLocation = widget.ensureCurrentLocation;
    setState(() {
      _requestingCurrentLocation = true;
      _locationRequestFailed = false;
      if (_origin?.isCurrentLocation == true) {
        _origin = null;
        _originController.clear();
        _originUsesLocation = true;
        _hasCurrentLocation = false;
      }
    });
    TripEndpoint? location;
    try {
      location = ensureLocation == null ? null : await ensureLocation(context);
    } on Exception {
      location = null;
    }
    if (!mounted) return;
    setState(() {
      _requestingCurrentLocation = false;
      _locationRequestFailed = location == null;
      if (location != null) _hasCurrentLocation = true;
    });
    if (location == null) return;
    _useLocation(location);
  }

  void _swapEndpoints() {
    final origin = _origin;
    final destination = _destination;
    if (origin == null || destination == null || _planning) return;
    _searchGeneration++;
    _debounce?.cancel();
    if (_remoteAbort?.isCompleted == false) _remoteAbort!.complete();
    _remoteAbort = null;
    _planGeneration++;
    widget.onCancelPlan?.call();
    setState(() {
      _origin = destination;
      _destination = origin;
      _originController.text = destination.name;
      _destinationController.text = origin.name;
      _originUsesLocation = false;
      _searchOrigin = false;
      _suggestions = const [];
      _plans = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canPlan =
        _destination != null &&
        !_requestingCurrentLocation &&
        (_originUsesLocation ? _hasCurrentLocation : _origin != null);
    final shownPlans = _plans == null
        ? const <TripPlan>[]
        : sortTripPlans(_plans!, _sort);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RumboSheetHandle(),
            Text(
              l10n.tripSearchTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TripEndpointRail(height: 132),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      TextField(
                        controller: _originController,
                        focusNode: _originFocus,
                        onTap: () {
                          setState(() {
                            _searchOrigin = true;
                            _suggestions = const [];
                          });
                        },
                        onChanged: (value) {
                          _searchOrigin = true;
                          _originUsesLocation = false;
                          _origin = null;
                          _search(value);
                        },
                        decoration: InputDecoration(
                          hintText: _originUsesLocation && _hasCurrentLocation
                              ? null
                              : _hasCurrentLocation
                              ? l10n.tripOriginLocationHint
                              : l10n.tripOriginStopHint,
                          labelText: l10n.tripOriginLabel,
                          helperText:
                              _origin?.isCurrentLocation == true &&
                                  _origin?.isApproximate == true &&
                                  _origin?.accuracyMeters != null
                              ? l10n.tripLocationAccuracyApproximate(
                                  _origin!.accuracyMeters!.round(),
                                )
                              : null,
                          suffixIcon: IconButton(
                            tooltip: l10n.tripUseCurrentLocation,
                            onPressed: _requestingCurrentLocation
                                ? null
                                : _selectCurrentLocation,
                            icon: _requestingCurrentLocation
                                ? const SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Symbols.my_location_rounded),
                          ),
                        ),
                      ),
                      if (_requestingCurrentLocation)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            l10n.tripGettingLocation,
                            key: const ValueKey('trip-location-loading'),
                          ),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _destinationController,
                        focusNode: _destinationFocus,
                        onTap: () {
                          setState(() {
                            _searchOrigin = false;
                            _suggestions = const [];
                          });
                        },
                        onChanged: (value) {
                          _searchOrigin = false;
                          _destination = null;
                          _search(value);
                        },
                        decoration: InputDecoration(
                          hintText: l10n.tripDestinationHint,
                          labelText: l10n.tripDestinationLabel,
                          suffixIcon: IconButton(
                            key: const ValueKey('trip-swap-endpoints'),
                            tooltip: l10n.tripSwapEndpoints,
                            onPressed:
                                _origin != null &&
                                    _destination != null &&
                                    !_planning
                                ? _swapEndpoints
                                : null,
                            icon: const Icon(Symbols.swap_vert_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_searching)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_searchError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l10n.tripSearchError(_friendlyUserError(_searchError!, l10n)),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              )
            else if (_activeController.text.trim().isNotEmpty &&
                _suggestions.isEmpty &&
                (_originFocus.hasFocus || _destinationFocus.hasFocus))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _remoteSearchEnabled &&
                          const MontevideoQueryParser()
                                  .parse(_activeController.text)
                                  .intent ==
                              QueryIntentKind.intersection
                      ? l10n.searchIntersectionNotConfirmed
                      : _remoteSearchEnabled
                      ? l10n.tripNoPlaces
                      : l10n.tripNoStops,
                ),
              )
            else if (_suggestions.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    final endpoint = _suggestions[index];
                    if (endpoint.route != null) {
                      return ListTile(
                        key: ValueKey(
                          'trip-endpoint-${_endpointKey(endpoint)}',
                        ),
                        leading: const Icon(Symbols.alt_route_rounded),
                        title: Text(endpoint.name),
                        subtitle: Text(l10n.searchKindRoute),
                        onTap: () {
                          if (widget.onRouteSelected != null) {
                            widget.onRouteSelected!(endpoint.route!);
                          } else {
                            _selectEndpoint(endpoint);
                          }
                        },
                      );
                    }
                    return ListTile(
                      key: ValueKey('trip-endpoint-${_endpointKey(endpoint)}'),
                      leading: Icon(
                        endpoint.stop == null
                            ? Symbols.place_rounded
                            : Symbols.directions_bus_rounded,
                      ),
                      title: Text(endpoint.name),
                      subtitle: endpoint.stop == null
                          ? Text(_endpointSubtitle(endpoint, l10n))
                          : endpoint.stop!.code.isEmpty
                          ? Text(l10n.tripStopResult)
                          : Text(
                              '${l10n.tripStopResult} · ${endpoint.stop!.code}',
                            ),
                      onTap: () => _selectEndpoint(endpoint),
                    );
                  },
                ),
              ),
            if (_activeController.text.trim().length >= 3 &&
                !_remoteSearchEnabled &&
                widget.onRemotePlaceSearchConsentRequested != null &&
                (_originFocus.hasFocus || _destinationFocus.hasFocus)) ...[
              const SizedBox(height: 8),
              Text(
                l10n.searchOnlinePlacesHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                key: const ValueKey('trip-search-online'),
                onPressed: _searching ? null : _searchOnline,
                icon: const Icon(Symbols.travel_explore_rounded),
                label: Text(l10n.searchOnlinePlacesAction),
              ),
            ],
            if (_showRemotePrivacy &&
                _remoteSearchEnabled &&
                _activeController.text.trim().length >= 3) ...[
              const SizedBox(height: 8),
              Text(
                l10n.tripGeocodingPrivacy,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.tripTimingLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const ValueKey('trip-timing-now'),
                  label: Text(l10n.tripTimingNow),
                  selected: _timingMode == TripTimingMode.departNow,
                  onSelected: _planning
                      ? null
                      : (_) => _selectTimingMode(TripTimingMode.departNow),
                ),
                ChoiceChip(
                  key: const ValueKey('trip-timing-depart-at'),
                  label: Text(l10n.tripTimingDepartAt),
                  selected: _timingMode == TripTimingMode.departAt,
                  onSelected: _planning
                      ? null
                      : (_) => _selectTimingMode(TripTimingMode.departAt),
                ),
                ChoiceChip(
                  key: const ValueKey('trip-timing-arrive-by'),
                  label: Text(l10n.tripTimingArriveBy),
                  selected: _timingMode == TripTimingMode.arriveBy,
                  onSelected: _planning
                      ? null
                      : (_) => _selectTimingMode(TripTimingMode.arriveBy),
                ),
              ],
            ),
            if (_timingMode != TripTimingMode.departNow) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    key: const ValueKey('trip-day-today'),
                    label: Text(l10n.tripDayToday),
                    selected: !_tomorrow,
                    onSelected: _planning ? null : (_) => _selectDay(false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    key: const ValueKey('trip-day-tomorrow'),
                    label: Text(l10n.tripDayTomorrow),
                    selected: _tomorrow,
                    onSelected: _planning ? null : (_) => _selectDay(true),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Tooltip(
                      message: l10n.tripChangeTime,
                      child: OutlinedButton.icon(
                        key: const ValueKey('trip-departure-time'),
                        onPressed: _planning ? null : _pickDepartureTime,
                        icon: const Icon(Symbols.schedule_rounded),
                        label: Text(_departureTimeText(context)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                key: const ValueKey('trip-timing-summary'),
                avatar: Icon(
                  _timingMode == TripTimingMode.arriveBy
                      ? Symbols.flag_rounded
                      : Symbols.schedule_rounded,
                  size: 18,
                ),
                label: Text(_timingSummary(l10n)),
              ),
            ),
            if (_isPast)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.tripPastTime,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              l10n.tripWalkingLimitLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final meters in PlannerConfig.walkingOptionsMeters)
                  ChoiceChip(
                    key: ValueKey('trip-walking-${meters.round()}'),
                    label: Text(l10n.tripWalkingMeters(meters.round())),
                    selected: _config.maximumWalkingMeters == meters,
                    onSelected: _planning
                        ? null
                        : (_) => _selectWalkingLimit(meters),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            PrimaryActionButton(
              onPressed: canPlan && !_planning ? _findPlans : null,
              icon: _planning
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.directions_bus_rounded),
              label: _planning ? l10n.tripSearchingTrips : l10n.tripShowTrips,
            ),
            if (_locationRequestFailed ||
                (_originUsesLocation && !_hasCurrentLocation))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  children: [
                    Text(
                      _locationRequestFailed
                          ? l10n.tripLocationRequestFailed
                          : l10n.tripLocationUnavailable,
                      textAlign: TextAlign.center,
                      key: const ValueKey('trip-location-status'),
                    ),
                    if (_locationRequestFailed &&
                        widget.onOpenLocationSettings != null)
                      TextButton.icon(
                        onPressed: () =>
                            unawaited(widget.onOpenLocationSettings!.call()),
                        icon: const Icon(Symbols.settings_rounded),
                        label: Text(l10n.locationOpenSettings),
                      ),
                  ],
                ),
              ),
            if (_planError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _PlanErrorCard(
                  message: l10n.tripPlanError(
                    _friendlyUserError(_planError!, l10n),
                  ),
                  onRetry: _findPlans,
                ),
              ),
            if (_planning)
              Padding(
                key: const ValueKey('trip-planning'),
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(l10n.tripSearchingTrips, textAlign: TextAlign.center),
                  ],
                ),
              ),
            if (_plans != null) ...[
              const SizedBox(height: 12),
              if (_plans!.isEmpty)
                _PlanEmptyState(
                  title: _lastTiming?.mode == TripTimingMode.arriveBy
                      ? l10n.tripNoArrivalTrips
                      : l10n.tripNoTrips,
                  suggestion: l10n.tripEmptySuggestions,
                  expandWalkingLabel: l10n.tripEmptyExpandWalking,
                  changeTimeLabel: l10n.tripEmptyChangeTime,
                  canExpandWalking:
                      _config.maximumWalkingMeters <
                      PlannerConfig.walkingOptionsMeters.last,
                  onExpandWalking: _expandWalking,
                  onChangeTime: _changeTimeFromEmptyState,
                )
              else ...[
                Text(
                  l10n.tripSortLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('trip-sort-fastest'),
                      label: Text(l10n.tripSortFastest),
                      selected: _sort == TripPlanSort.fastest,
                      onSelected: (_) =>
                          setState(() => _sort = TripPlanSort.fastest),
                    ),
                    ChoiceChip(
                      key: const ValueKey('trip-sort-least-walking'),
                      label: Text(l10n.tripSortLeastWalking),
                      selected: _sort == TripPlanSort.leastWalking,
                      onSelected: (_) =>
                          setState(() => _sort = TripPlanSort.leastWalking),
                    ),
                    ChoiceChip(
                      key: const ValueKey('trip-sort-fewest-transfers'),
                      label: Text(l10n.tripSortFewestTransfers),
                      selected: _sort == TripPlanSort.fewestTransfers,
                      onSelected: (_) =>
                          setState(() => _sort = TripPlanSort.fewestTransfers),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final plan in shownPlans)
                        _TripPlanCard(
                          plan: plan,
                          onSelected: widget.onPlanSelected == null
                              ? null
                              : () => widget.onPlanSelected!(
                                  plan,
                                  _originUsesLocation ? null : _origin,
                                  _destination!,
                                ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
            const SizedBox(height: 8),
            Text(l10n.tripStaticScheduleNotice, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _PlanErrorCard extends StatelessWidget {
  const _PlanErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      key: const ValueKey('trip-plan-error'),
      child: EmptyState(
        icon: Icon(
          Symbols.error_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        title: l10n.tripPlanErrorTitle,
        message: message,
        iconSize: 24,
        footer: TextButton(
          key: const ValueKey('trip-plan-retry'),
          onPressed: onRetry,
          child: Text(l10n.actionRetry),
        ),
      ),
    );
  }
}

class _PlanEmptyState extends StatelessWidget {
  const _PlanEmptyState({
    required this.title,
    required this.suggestion,
    required this.expandWalkingLabel,
    required this.changeTimeLabel,
    required this.canExpandWalking,
    required this.onExpandWalking,
    required this.onChangeTime,
  });

  final String title;
  final String suggestion;
  final String expandWalkingLabel;
  final String changeTimeLabel;
  final bool canExpandWalking;
  final VoidCallback onExpandWalking;
  final VoidCallback onChangeTime;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      key: const ValueKey('trip-empty-state'),
      icon: Icon(
        Symbols.alt_route_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: title,
      message: suggestion,
      iconSize: 24,
      footer: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (canExpandWalking)
            OutlinedButton.icon(
              key: const ValueKey('trip-empty-expand-walking'),
              onPressed: onExpandWalking,
              icon: const Icon(Symbols.directions_walk_rounded),
              label: Text(expandWalkingLabel),
            ),
          OutlinedButton.icon(
            key: const ValueKey('trip-empty-change-time'),
            onPressed: onChangeTime,
            icon: const Icon(Symbols.schedule_rounded),
            label: Text(changeTimeLabel),
          ),
        ],
      ),
    );
  }
}

class _TripPlanCard extends StatelessWidget {
  const _TripPlanCard({required this.plan, this.onSelected});

  final TripPlan plan;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final transitLegs = plan.legs
        .where((leg) => leg.kind == TripLegKind.transit)
        .toList(growable: false);
    final lines = [for (final leg in transitLegs) _lineLabel(leg)]
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    final walkingMinutes = _walkingMinutes(plan);
    final departure = _clock(plan.requestedDeparture);
    final arrival = _clock(plan.arrivalTime);
    final semanticLabel = l10n.tripPlanSemantics(
      departure,
      arrival,
      plan.duration.inMinutes,
      walkingMinutes,
      plan.transferCount,
      lines.isEmpty ? l10n.tripPlanNoLines : lines.join(', '),
    );

    return ItinerarySummaryCard(
      lines: [
        for (final line in lines)
          LineChip(
            label: line,
            backgroundColor: theme.colorScheme.primary,
            compact: true,
          ),
      ],
      headingLabel: l10n.tripPlanTimes(departure, arrival),
      durationLabel: l10n.tripPlanDuration(plan.duration.inMinutes),
      walkingLabel: l10n.tripPlanWalkingMinutes(walkingMinutes),
      transfersLabel: l10n.tripPlanTransfers(plan.transferCount),
      emptyLinesLabel: l10n.tripWalkOnly(plan.totalWalkingMeters.round()),
      footerLabel: l10n.tripScheduledTimes,
      semanticsLabel: semanticLabel,
      onTap: onSelected,
    );
  }
}

String _lineLabel(TripLeg leg) {
  final route = leg.route;
  if (route == null) return '';
  return route.shortName.isNotEmpty ? route.shortName : route.id;
}

int _walkingMinutes(TripPlan plan) {
  var seconds = 0;
  for (final leg in plan.legs) {
    if (leg.kind == TripLegKind.walking) {
      seconds += leg.arrivalTime.difference(leg.departureTime).inSeconds;
    }
  }
  if (seconds > 0) return (seconds / 60).ceil();
  if (plan.totalWalkingMeters <= 0) return 0;

  final defaultSpeed = const PlannerConfig().walkingSpeedMetersPerSecond;
  return (plan.totalWalkingMeters / defaultSpeed / 60).ceil();
}

String _friendlyUserError(Object error, AppLocalizations l10n) {
  final raw = error.toString().toLowerCase();
  if (raw.contains('timeout') || raw.contains('timed out')) {
    return l10n.searchPlacesServiceError;
  }
  if (raw.contains('socket') ||
      raw.contains('network') ||
      raw.contains('failed host lookup') ||
      raw.contains('connection')) {
    return l10n.searchPlacesOfflineError;
  }
  if (raw.contains('http') || raw.contains('502') || raw.contains('503')) {
    return l10n.searchPlacesServiceError;
  }
  return l10n.searchPlacesServiceError;
}

String _clock(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
