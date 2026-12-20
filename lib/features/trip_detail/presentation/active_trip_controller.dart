import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/transit_config.dart';
import '../../map/domain/location_repository.dart';
import '../../map/presentation/map_location_controller.dart';
import '../../settings/presentation/privacy_preferences.dart';
import '../../stops_and_lines/data/montevideo_realtime_bus_source.dart';
import '../../stops_and_lines/domain/transit_models.dart';
import '../../stops_and_lines/domain/transit_repository.dart';
import '../data/active_trip_notifications.dart';
import '../data/active_trip_storage.dart';
import '../domain/active_trip_tracker.dart';
import '../domain/bus_ride_matcher.dart';

final activeTripNotificationsProvider = Provider<ActiveTripNotifications>(
  (ref) => LocalActiveTripNotifications(),
);

final activeTripStorageProvider = Provider<ActiveTripStorage>(
  (ref) => SharedPreferencesActiveTripStorage(),
);

/// Fuente de posiciones GPS públicas usada para reconocer el bus que se está
/// usando durante un viaje activo. Se consulta solo mientras hay un viaje y
/// respeta la preferencia de "buses en vivo".
final activeTripBusSourceProvider = Provider<RealtimeBusSource?>((ref) {
  if (transitConfig.realtimeEndpoint.isEmpty) return null;
  final source = MontevideoRealtimeBusSource(transitConfig.realtimeEndpoint);
  ref.onDispose(source.close);
  return source;
});

final activeTripControllerProvider =
    NotifierProvider<ActiveTripController, ActiveTripState>(
      ActiveTripController.new,
    );

enum ActiveTripStartResult {
  started,
  alreadyActive,
  unsupportedPlatform,
  serviceDisabled,
  locationPermissionRequired,
  backgroundPermissionRequired,
  locationUnavailable,
  notificationsPermissionRequired,
  storageUnavailable,
  invalidRoute,
}

class ActiveTripState {
  const ActiveTripState({
    this.isActive = false,
    this.isTracking = false,
    this.targetStopName,
    this.stopsRemaining,
    this.nextStopName,
    this.progress = 0,
    this.busDetected = false,
    this.busCandidates = const [],
    this.busCode,
    this.busLine,
    this.isAlightAlertSent = false,
    this.error,
  });

  final bool isActive;
  final bool isTracking;
  final String? targetStopName;
  final int? stopsRemaining;
  final String? nextStopName;

  /// Avance del viaje entre 0 y 1.
  final double progress;

  /// true cuando la posición del teléfono coincide con un bus de la línea y
  /// variante del viaje.
  final bool busDetected;
  final List<BusPosition> busCandidates;
  final int? busCode;
  final String? busLine;
  final bool isAlightAlertSent;
  final String? error;
}

class ActiveTripController extends Notifier<ActiveTripState> {
  static const _busPollInterval = Duration(seconds: 20);

  StreamSubscription<DeviceLocation>? _subscription;
  ActiveTripTracker? _tracker;
  ActiveTripSnapshot? _snapshot;
  Future<void> _restoreFuture = Future<void>.value();
  Timer? _busTimer;
  DeviceLocation? _lastLocation;
  BusPosition? _detectedBus;
  Object? _selectedBusSourceId;
  bool _busPollInFlight = false;
  bool _busDetectionActive = false;
  int _busMisses = 0;
  bool _disposed = false;

  @override
  ActiveTripState build() {
    _restoreFuture = _restoreSavedTrip();
    ref.onDispose(() {
      _disposed = true;
      _busTimer?.cancel();
      unawaited(_subscription?.cancel());
      // The operating system owns the foreground service while the app is
      // backgrounded. A process restart rehydrates its progress from storage.
    });
    return const ActiveTripState();
  }

  Future<void> get ready => _restoreFuture;

  Future<ActiveTripStartResult> start({
    required List<Stop> variantStops,
    required Stop destinationStop,
    required String progressTitle,
    required String progressBody,
    required String progressBodySingular,
    required String alertTitle,
    required String alertBody,
    required String backgroundNotificationText,
    String? boardingStopId,
    Shape? shape,
    String? lineLabel,
    int? externalVariantId,
    List<ActiveTripRide>? rides,
  }) async {
    await _restoreFuture;
    if (state.isActive) return ActiveTripStartResult.alreadyActive;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return ActiveTripStartResult.unsupportedPlatform;
    }
    final journeyRides = rides == null || rides.isEmpty
        ? <ActiveTripRide>[
            ActiveTripRide(
              variantStops: List.unmodifiable(variantStops),
              destinationStopId: destinationStop.id,
              targetStopName: destinationStop.name,
              boardingStopId: boardingStopId,
              lineLabel: lineLabel,
              externalVariantId: externalVariantId,
              shape: shape,
            ),
          ]
        : rides;
    final currentRide = journeyRides.first;
    final targetIndex = currentRide.variantStops.indexWhere(
      (stop) => stop.id == currentRide.destinationStopId,
    );
    if (targetIndex <= 0) return ActiveTripStartResult.invalidRoute;

    final locationRepository = ref.read(locationRepositoryProvider);
    if (!await locationRepository.isLocationServiceEnabled()) {
      return ActiveTripStartResult.serviceDisabled;
    }
    var locationPermission = await locationRepository.checkPermission();
    if (locationPermission != LocationPermissionStatus.granted) {
      locationPermission = await locationRepository.requestPermission();
    }
    if (locationPermission != LocationPermissionStatus.granted) {
      return ActiveTripStartResult.locationPermissionRequired;
    }
    // Android's foreground location service can continue an explicitly
    // started trip with while-in-use permission. iOS requires Always access
    // to keep location updates running after the app is backgrounded.
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        !await locationRepository.hasBackgroundPermission() &&
        !await locationRepository.requestBackgroundPermission()) {
      return ActiveTripStartResult.backgroundPermissionRequired;
    }

    final notifications = ref.read(activeTripNotificationsProvider);
    if (!await notifications.requestPermission()) {
      return ActiveTripStartResult.notificationsPermissionRequired;
    }

    final DeviceLocation initialLocation;
    try {
      initialLocation = await locationRepository.getCurrentLocation();
    } on LocationRepositoryException {
      return ActiveTripStartResult.locationUnavailable;
    }

    final tracker = ActiveTripTracker(
      stops: currentRide.variantStops,
      destinationStopId: currentRide.destinationStopId,
      boardingStopId: currentRide.boardingStopId,
      shape: currentRide.shape,
    );
    final initialProgress = tracker.update(
      initialLocation.latitude,
      initialLocation.longitude,
      accuracyMeters: initialLocation.accuracyMeters,
    );
    final snapshot = ActiveTripSnapshot(
      variantStops: currentRide.variantStops,
      destinationStopId: currentRide.destinationStopId,
      targetStopName: currentRide.targetStopName,
      stopsRemaining: initialProgress.stopsRemaining,
      progressTitle: progressTitle,
      progressBody: progressBody,
      progressBodySingular: progressBodySingular,
      alertTitle: alertTitle,
      alertBody: alertBody,
      backgroundNotificationText: backgroundNotificationText,
      isAlightAlertSent: initialProgress.shouldAlert,
      boardingStopId: currentRide.boardingStopId,
      lineLabel: currentRide.lineLabel,
      externalVariantId: currentRide.externalVariantId,
      shape: currentRide.shape,
      pendingRides: List.unmodifiable(journeyRides.skip(1)),
    );
    try {
      await ref.read(activeTripStorageProvider).write(snapshot);
    } on Exception {
      return ActiveTripStartResult.storageUnavailable;
    }

    _snapshot = snapshot;
    _tracker = tracker;
    _lastLocation = initialLocation;
    state = ActiveTripState(
      isActive: true,
      isTracking: true,
      targetStopName: currentRide.targetStopName,
      stopsRemaining: initialProgress.stopsRemaining,
      nextStopName: initialProgress.nextStopName,
      progress: initialProgress.progress,
      isAlightAlertSent: initialProgress.shouldAlert,
    );
    await _showProgress(snapshot, initialProgress.stopsRemaining);
    if (initialProgress.shouldAlert) {
      await notifications.showAlightAlert(
        alertTitle,
        alertBody.replaceAll('{stop}', currentRide.targetStopName),
      );
    }
    _listenForLocation(locationRepository, snapshot);
    _startBusDetection();
    return ActiveTripStartResult.started;
  }

  Future<void> _restoreSavedTrip() async {
    ActiveTripSnapshot? snapshot;
    try {
      snapshot = await ref.read(activeTripStorageProvider).read();
    } on Exception {
      return;
    }
    if (!ref.mounted || _disposed || snapshot == null) return;
    final destinationIndex = snapshot.variantStops.indexWhere(
      (stop) => stop.id == snapshot!.destinationStopId,
    );
    if (destinationIndex <= 0) {
      await ref.read(activeTripStorageProvider).clear();
      return;
    }
    _snapshot = snapshot;
    final restoredTracker = ActiveTripTracker(
      stops: snapshot.variantStops,
      destinationStopId: snapshot.destinationStopId,
      boardingStopId: snapshot.boardingStopId,
      shape: snapshot.shape,
      initialFurthestIndex: destinationIndex - snapshot.stopsRemaining,
    );
    if (snapshot.isAlightAlertSent) restoredTracker.markAlightAlertSent();
    _tracker = restoredTracker;
    final totalStops = destinationIndex - restoredTracker.initialFurthestIndex;
    final restoredProgress = totalStops <= 0
        ? 1.0
        : (1 - snapshot.stopsRemaining / totalStops).clamp(0.0, 1.0);
    state = ActiveTripState(
      isActive: true,
      targetStopName: snapshot.targetStopName,
      stopsRemaining: snapshot.stopsRemaining,
      nextStopName: restoredTracker.nextStop?.name,
      progress: restoredProgress,
      isAlightAlertSent: snapshot.isAlightAlertSent,
    );

    final locationRepository = ref.read(locationRepositoryProvider);
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS) ||
        !await locationRepository.isLocationServiceEnabled() ||
        await locationRepository.checkPermission() !=
            LocationPermissionStatus.granted ||
        (defaultTargetPlatform == TargetPlatform.iOS &&
            !await locationRepository.hasBackgroundPermission())) {
      return;
    }
    if (!ref.mounted || _disposed) return;
    state = ActiveTripState(
      isActive: true,
      isTracking: true,
      targetStopName: snapshot.targetStopName,
      stopsRemaining: snapshot.stopsRemaining,
      nextStopName: restoredTracker.nextStop?.name,
      progress: restoredProgress,
      isAlightAlertSent: snapshot.isAlightAlertSent,
    );
    try {
      await _showProgress(snapshot, snapshot.stopsRemaining);
    } on Exception {
      // The saved trip remains available even if notification access changed.
    }
    _listenForLocation(locationRepository, snapshot);
    _startBusDetection();
  }

  void _listenForLocation(
    LocationRepository locationRepository,
    ActiveTripSnapshot snapshot,
  ) {
    _subscription = locationRepository
        .watchActiveTripLocation(
          notificationTitle: snapshot.progressTitle,
          notificationText: snapshot.backgroundNotificationText,
        )
        .listen(
          (position) => unawaited(_onLocation(position)),
          onError: (Object error, StackTrace stack) {
            if (_disposed || !ref.mounted) return;
            state = ActiveTripState(
              isActive: true,
              targetStopName: state.targetStopName,
              stopsRemaining: state.stopsRemaining,
              nextStopName: state.nextStopName,
              progress: state.progress,
              busDetected: state.busDetected,
              busCandidates: state.busCandidates,
              busCode: state.busCode,
              busLine: state.busLine,
              isAlightAlertSent: state.isAlightAlertSent,
              error: error.toString(),
            );
          },
        );
  }

  Future<void> _onLocation(
    DeviceLocation position, {
    BusPosition? busPosition,
    bool busPositionConfirmed = false,
  }) async {
    var tracker = _tracker;
    var snapshot = _snapshot;
    if (tracker == null || snapshot == null || _disposed || !ref.mounted) {
      return;
    }
    _lastLocation = position;
    var progress = tracker.update(
      position.latitude,
      position.longitude,
      accuracyMeters: position.accuracyMeters,
      busPosition: busPosition ?? _detectedBus,
      busPositionConfirmed: busPositionConfirmed,
    );
    var rideChanged = false;

    // Al terminar un tramo con transbordo, el seguimiento continúa en el
    // siguiente bus sin perder el viaje activo ni la notificación.
    if (progress.stopsRemaining == 0 && snapshot.hasNextRide) {
      final nextSnapshot = snapshot.advanceToNextRide(stopsRemaining: 0);
      final nextTracker = ActiveTripTracker(
        stops: nextSnapshot.variantStops,
        destinationStopId: nextSnapshot.destinationStopId,
        boardingStopId: nextSnapshot.boardingStopId,
        shape: nextSnapshot.shape,
      );
      final nextProgress = nextTracker.update(
        position.latitude,
        position.longitude,
        accuracyMeters: position.accuracyMeters,
      );
      tracker = nextTracker;
      snapshot = nextSnapshot.copyWith(
        stopsRemaining: nextProgress.stopsRemaining,
        isAlightAlertSent: nextProgress.shouldAlert,
      );
      progress = nextProgress;
      rideChanged = true;
    }

    final busDetected = _detectedBus != null;
    final countChanged = state.stopsRemaining != progress.stopsRemaining;
    final alertChanged = progress.shouldAlert && !state.isAlightAlertSent;
    final busChanged =
        state.busDetected != busDetected ||
        state.busCode != _detectedBus?.busCode ||
        state.busLine != _detectedBus?.lineLabel ||
        state.nextStopName != progress.nextStopName ||
        (state.busCandidates.isNotEmpty && busDetected);
    if (!countChanged && !alertChanged && !busChanged && !rideChanged) return;

    final updatedSnapshot = rideChanged
        ? snapshot
        : snapshot.copyWith(
            stopsRemaining: progress.stopsRemaining,
            isAlightAlertSent: state.isAlightAlertSent || alertChanged,
          );
    _tracker = tracker;
    _snapshot = updatedSnapshot;
    if (rideChanged) _restartBusDetection();
    try {
      await ref.read(activeTripStorageProvider).write(updatedSnapshot);
    } on Exception {
      // In-memory progress and user notifications still update if storage is
      // temporarily unavailable; the next position retries persistence.
    }
    if (_disposed || !ref.mounted) return;
    state = ActiveTripState(
      isActive: true,
      isTracking: true,
      targetStopName: updatedSnapshot.targetStopName,
      stopsRemaining: progress.stopsRemaining,
      nextStopName: progress.nextStopName,
      progress: progress.progress,
      busDetected: busDetected,
      busCandidates: busDetected ? const [] : state.busCandidates,
      busCode: _detectedBus?.busCode,
      busLine: _detectedBus?.lineLabel,
      isAlightAlertSent: updatedSnapshot.isAlightAlertSent,
    );
    if (countChanged || rideChanged) {
      await _showProgress(updatedSnapshot, progress.stopsRemaining);
    }
    if (alertChanged) {
      await ref
          .read(activeTripNotificationsProvider)
          .showAlightAlert(
            updatedSnapshot.alertTitle,
            updatedSnapshot.alertBody.replaceAll(
              '{stop}',
              updatedSnapshot.targetStopName,
            ),
          );
    }
  }

  void _restartBusDetection() {
    _busTimer?.cancel();
    _busTimer = null;
    _busDetectionActive = false;
    _busMisses = 0;
    _detectedBus = null;
    _selectedBusSourceId = null;
    _startBusDetection();
  }

  Future<void> selectBus(BusPosition candidate) async {
    final snapshot = _snapshot;
    final location = _lastLocation;
    if (snapshot == null ||
        location == null ||
        !_busDetectionActive ||
        !state.busCandidates.any(
          (item) => item.sourceId == candidate.sourceId,
        )) {
      return;
    }
    final selected = matchRideBusBySourceId(
      positions: state.busCandidates,
      lineLabel: snapshot.lineLabel ?? '',
      externalVariantId: snapshot.externalVariantId,
      sourceId: candidate.sourceId,
      now: DateTime.now(),
    );
    if (selected == null) return;

    _selectedBusSourceId = selected.sourceId;
    _detectedBus = selected;
    _busMisses = 0;
    await _onLocation(
      location,
      busPosition: selected,
      busPositionConfirmed: true,
    );
  }

  void _startBusDetection() {
    final snapshot = _snapshot;
    if (snapshot == null ||
        snapshot.lineLabel == null ||
        snapshot.lineLabel!.trim().isEmpty ||
        ref.read(liveBusesEnabledProvider).asData?.value == false ||
        ref.read(activeTripBusSourceProvider) == null) {
      return;
    }
    _busDetectionActive = true;
    _busTimer?.cancel();
    _busTimer = Timer.periodic(_busPollInterval, (_) => unawaited(_pollBus()));
    unawaited(_pollBus());
  }

  Future<void> _pollBus() async {
    final snapshot = _snapshot;
    final location = _lastLocation;
    if (!_busDetectionActive ||
        snapshot == null ||
        location == null ||
        _busPollInFlight ||
        _disposed ||
        !ref.mounted) {
      return;
    }
    if (ref.read(liveBusesEnabledProvider).asData?.value == false) {
      _clearDetectedBus();
      return;
    }
    final source = ref.read(activeTripBusSourceProvider);
    final lineLabel = snapshot.lineLabel;
    if (source == null || lineLabel == null || lineLabel.trim().isEmpty) {
      return;
    }
    _busPollInFlight = true;
    try {
      final busSnapshot = await source.fetch(lines: {lineLabel});
      if (_disposed || !ref.mounted) return;
      final now = DateTime.now();
      final selectedSourceId = _selectedBusSourceId;
      if (selectedSourceId != null) {
        final selected = matchRideBusBySourceId(
          positions: busSnapshot.positions,
          lineLabel: lineLabel,
          externalVariantId: snapshot.externalVariantId,
          sourceId: selectedSourceId,
          now: now,
        );
        if (selected == null) {
          _busMisses++;
          if (_busMisses >= 2) _clearDetectedBus();
          return;
        }
        _busMisses = 0;
        _detectedBus = selected;
        await _onLocation(
          location,
          busPosition: selected,
          busPositionConfirmed: true,
        );
        return;
      }

      final candidates = matchRideBusCandidates(
        positions: busSnapshot.positions,
        lineLabel: lineLabel,
        externalVariantId: snapshot.externalVariantId,
        latitude: location.latitude,
        longitude: location.longitude,
        accuracyMeters: location.accuracyMeters,
        now: now,
      );
      if (candidates.isEmpty) {
        _busMisses++;
        if (_busMisses >= 2) _clearDetectedBus();
        return;
      }
      _busMisses = 0;
      if (candidates.length > 1) {
        state = ActiveTripState(
          isActive: state.isActive,
          isTracking: state.isTracking,
          targetStopName: state.targetStopName,
          stopsRemaining: state.stopsRemaining,
          nextStopName: state.nextStopName,
          progress: state.progress,
          busCandidates: List.unmodifiable(
            candidates.map((match) => match.position),
          ),
          isAlightAlertSent: state.isAlightAlertSent,
          error: state.error,
        );
        return;
      }
      final selected = candidates.single.position;
      _selectedBusSourceId = selected.sourceId;
      _detectedBus = selected;
      await _onLocation(
        location,
        busPosition: selected,
        busPositionConfirmed: true,
      );
    } on Exception catch (error) {
      if (kDebugMode) debugPrint('[active_trip] bus detection failed: $error');
    } finally {
      _busPollInFlight = false;
    }
  }

  void _clearDetectedBus() {
    if (_detectedBus == null &&
        _selectedBusSourceId == null &&
        state.busCandidates.isEmpty) {
      return;
    }
    _detectedBus = null;
    _selectedBusSourceId = null;
    if (!ref.mounted || _disposed) return;
    state = ActiveTripState(
      isActive: state.isActive,
      isTracking: state.isTracking,
      targetStopName: state.targetStopName,
      stopsRemaining: state.stopsRemaining,
      nextStopName: state.nextStopName,
      progress: state.progress,
      busCandidates: const [],
      isAlightAlertSent: state.isAlightAlertSent,
      error: state.error,
    );
  }

  Future<void> _showProgress(
    ActiveTripSnapshot snapshot,
    int stopsRemaining,
  ) async {
    final template = stopsRemaining <= 0
        ? snapshot.alertBody
        : stopsRemaining == 1
        ? snapshot.progressBodySingular
        : snapshot.progressBody;
    await ref
        .read(activeTripNotificationsProvider)
        .showProgress(
          snapshot.progressTitle,
          template
              .replaceAll('{stops}', '$stopsRemaining')
              .replaceAll('{stop}', snapshot.targetStopName),
        );
  }

  Future<void> stop() async {
    _busDetectionActive = false;
    _busTimer?.cancel();
    _busTimer = null;
    _detectedBus = null;
    _selectedBusSourceId = null;
    _lastLocation = null;
    await _subscription?.cancel();
    _subscription = null;
    _tracker = null;
    _snapshot = null;
    await ref.read(activeTripStorageProvider).clear();
    state = const ActiveTripState();
    await ref.read(activeTripNotificationsProvider).cancel();
  }
}
