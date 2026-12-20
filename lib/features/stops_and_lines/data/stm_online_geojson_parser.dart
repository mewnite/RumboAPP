import 'dart:convert';

import '../../../core/config/transit_config.dart';
import '../domain/transit_models.dart';

class UruguayBounds {
  const UruguayBounds({
    this.minimumLatitude = -35.2,
    this.maximumLatitude = -30.0,
    this.minimumLongitude = -58.5,
    this.maximumLongitude = -53.0,
  });
  final double minimumLatitude,
      maximumLatitude,
      minimumLongitude,
      maximumLongitude;
}

RealtimeSnapshot parseStmOnlineGeoJson(
  String json,
  DateTime receivedAt, {
  UruguayBounds bounds = const UruguayBounds(
    minimumLatitude: transitMinimumLatitude,
    maximumLatitude: transitMaximumLatitude,
    minimumLongitude: transitMinimumLongitude,
    maximumLongitude: transitMaximumLongitude,
  ),
}) {
  final decoded = jsonDecode(json);
  if (decoded is! Map<String, dynamic> ||
      decoded['type'] != 'FeatureCollection' ||
      decoded['features'] is! List) {
    throw const FormatException(
      'GeoJSON STM inválido: se esperaba FeatureCollection.',
    );
  }

  final reasons = <String, int>{};
  var discarded = 0;
  var duplicates = 0;
  final positionsById = <String, BusPosition>{};
  void discard(String reason) {
    discarded++;
    reasons.update(reason, (count) => count + 1, ifAbsent: () => 1);
  }

  int? intValue(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    if (value is String) return int.tryParse(value);
    return null;
  }

  String? stringValue(Object? value) {
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    return null;
  }

  /// La API puede publicar `busId` como `"bus:empresa:unidad"` o
  /// `"empresa:unidad"`; el código de unidad es el último segmento.
  ({int company, int bus})? parseBusIdentity(Object? value) {
    if (value is num) {
      final parsed = intValue(value);
      return parsed == null ? null : (company: 0, bus: parsed);
    }
    if (value is String) {
      final match = RegExp(
        r'^\s*(?:bus\s*:\s*)?(?:(\d+)\s*:\s*)?(\d+)\s*$',
        caseSensitive: false,
      ).firstMatch(value);
      if (match == null) return null;
      final bus = int.tryParse(match.group(2)!);
      if (bus == null) return null;
      final company = int.tryParse(match.group(1) ?? '') ?? 0;
      return (company: company, bus: bus);
    }
    return null;
  }

  for (final rawFeature in decoded['features'] as List) {
    if (rawFeature is! Map<String, dynamic>) {
      discard('feature_malformada');
      continue;
    }
    final geometry = rawFeature['geometry'];
    if (geometry is! Map<String, dynamic> ||
        geometry['type'] != 'Point' ||
        geometry['coordinates'] is! List) {
      discard('geometria_ausente_o_invalida');
      continue;
    }
    final coordinates = geometry['coordinates'] as List;
    if (coordinates.length < 2 ||
        coordinates[0] is! num ||
        coordinates[1] is! num) {
      discard('coordenadas_invalidas');
      continue;
    }
    final longitude = (coordinates[0] as num).toDouble();
    final latitude = (coordinates[1] as num).toDouble();
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      discard('coordenadas_fuera_de_rango');
      continue;
    }
    if (latitude < bounds.minimumLatitude ||
        latitude > bounds.maximumLatitude ||
        longitude < bounds.minimumLongitude ||
        longitude > bounds.maximumLongitude) {
      discard('fuera_de_uruguay');
      continue;
    }
    final properties = rawFeature['properties'];
    if (properties is! Map<String, dynamic>) {
      discard('propiedades_ausentes');
      continue;
    }
    final id = properties['id'];
    final busIdentity = parseBusIdentity(
      properties['codigoBus'] ?? properties['busId'],
    );
    final fieldCompany =
        intValue(properties['codigoEmpresa']) ??
        intValue(properties['companyId']) ??
        0;
    final company = fieldCompany > 0 ? fieldCompany : busIdentity?.company ?? 0;
    final bus = busIdentity?.bus;
    final variant = intValue(
      properties['variante'] ?? properties['lineVariantId'],
    );
    final destinationCode =
        stringValue(properties['destino']) ??
        stringValue(properties['destinationId']) ??
        stringValue(properties['destination']) ??
        '';
    final lineType = intValue(properties['tipoLinea']) ?? 0;
    final subsystem =
        intValue(properties['subsistema'] ?? properties['subsystem']) ?? 0;
    final speedValue = properties['velocidad'] ?? properties['speed'];
    final speed = speedValue is num
        ? speedValue.toDouble()
        : double.tryParse(speedValue?.toString() ?? '');
    final line = stringValue(properties['linea'] ?? properties['line']);
    final subline =
        stringValue(properties['sublinea'] ?? properties['subline']) ?? '';
    final destination =
        stringValue(properties['destinoDesc']) ??
        stringValue(properties['destination']) ??
        '';
    final lineTypeName = stringValue(properties['tipoLineaDesc']) ?? 'Ómnibus';
    final subsystemName =
        stringValue(
          properties['subsistemaDesc'] ??
              properties['subsystem'] ??
              properties['company'],
        ) ??
        'STM';
    final reportedAt = DateTime.tryParse(
      stringValue(properties['timestamp']) ?? '',
    );
    if (id == null ||
        bus == null ||
        variant == null ||
        speed == null ||
        !speed.isFinite ||
        line == null) {
      discard('campos_obligatorios_ausentes_o_invalidos');
      continue;
    }
    final key = '${id.runtimeType}:$id';
    if (positionsById.containsKey(key)) {
      duplicates++;
      discard('id_duplicado');
    }
    positionsById[key] = BusPosition(
      sourceId: id,
      companyCode: company,
      busCode: bus,
      variantId: variant,
      lineLabel: line,
      sublineDescription: subline,
      destinationCode: destinationCode,
      destinationName: destination,
      lineTypeCode: lineType,
      lineTypeName: lineTypeName,
      subsystemCode: subsystem,
      subsystemName: subsystemName,
      latitude: latitude,
      longitude: longitude,
      speedKmh: speed,
      receivedAt: reportedAt ?? receivedAt,
      rawExtras: <String, Object?>{
        if (properties.containsKey('frecuencia'))
          'frecuencia': properties['frecuencia'],
        if (properties.containsKey('frecuency'))
          'frecuency': properties['frecuency'],
        if (properties.containsKey('version')) 'version': properties['version'],
      },
    );
  }
  return RealtimeSnapshot(
    positions: positionsById.values.toList(growable: false),
    discardedCount: discarded,
    duplicateCount: duplicates,
    discardReasons: reasons,
  );
}
