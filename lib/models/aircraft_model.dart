


class AircraftInfo {
  // ─────────────────────────────────────────────
  // RAW MESSAGES (SOURCE OF TRUTH)
  // ─────────────────────────────────────────────
  final Map<String, Map<String, dynamic>> messagesByType;

  Map<String, dynamic>? _msgFor(List<String> types) {
    for (final type in types) {
      final exact = messagesByType[type];
      if (exact != null && exact.isNotEmpty) {
        return exact;
      }

      final match = messagesByType.entries.firstWhere(
        (entry) => entry.key.toUpperCase().trim() == type.toUpperCase().trim(),
        orElse: () => const MapEntry('', {}),
      );

      if (match.key.isNotEmpty && match.value.isNotEmpty) {
        return match.value;
      }
    }

    return null;
  }

  double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  int? _parseInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  bool? _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (['true', 'yes', 'valid', 'ok', '1'].contains(normalized)) return true;
      if (['false', 'no', 'invalid', 'fail', '0'].contains(normalized)) return false;
    }
    return null;
  }

  bool? _readBoolFromPayload(Map<String, dynamic>? payload) {
    if (payload == null) return null;

    final normalized = <String, dynamic>{
      for (final entry in payload.entries)
        entry.key.toLowerCase().trim(): entry.value,
    };

    const aliases = [
      'crc_valid',
      'crcvalid',
      'crc',
      'crc_ok',
      'crc_status',
      'crc_pass',
      'valid_crc',
      'is_crc_valid',
    ];

    for (final alias in aliases) {
      final parsed = _parseBool(normalized[alias]);
      if (parsed != null) return parsed;
    }

    return null;
  }

  double? _readDoubleFromPayload(Map<String, dynamic>? payload) {
    if (payload == null) return null;

    final normalized = <String, dynamic>{
      for (final entry in payload.entries)
        entry.key.toLowerCase().trim(): entry.value,
    };

    const aliases = [
      'snr_db',
      'snrdb',
      'snr',
      'signal_snr',
      'snr_db_db',
      'snr_value',
    ];

    for (final alias in aliases) {
      final value = normalized[alias];
      if (value == null) continue;
      final parsed = _parseDouble(value);
      if (parsed != null) return parsed;
    }

    return null;
  }

  T? _read<T>(List<String> types, String key) {
    final payload = _msgFor(types);
    final value = payload?[key];

    if (value is T) {
      return value;
    }

    if (T == double) {
      return _parseDouble(value) as T?;
    }

    if (T == int) {
      return _parseInt(value) as T?;
    }

    if (T == bool) {
      return _parseBool(value) as T?;
    }

    return null;
  }

  // ─────────────────────────────────────────────
  // CORE IDENTITY
  // ─────────────────────────────────────────────
  final String icao;
  final String callsign;
  final String messageType;

  // ─────────────────────────────────────────────
  // ADS-B META (optional global fields)
  // ─────────────────────────────────────────────
  final int? df;
  final int? typecode;
  final int? shiftIndex;
  final String? hexMessage;
  final String? capturedAt;
  final String? lastUpdate;

  // ─────────────────────────────────────────────
  // POSITION (computed from messagesByType)
  // ─────────────────────────────────────────────
  double? get latitude =>
      _read<double>(['POSITION', 'AIRBORNE_POSITION', 'AIRBORN_POSITION', 'SURFACE_POSITION'], 'latitude');

  double? get longitude =>
      _read<double>(['POSITION', 'AIRBORNE_POSITION', 'AIRBORN_POSITION', 'SURFACE_POSITION'], 'longitude');

  double? get altitudeFt =>
      _read<double>(['POSITION', 'AIRBORNE_POSITION', 'AIRBORN_POSITION', 'SURFACE_POSITION'], 'altitude_ft');

  double? get altitudeM =>
      _read<double>(['POSITION', 'AIRBORNE_POSITION', 'AIRBORN_POSITION', 'SURFACE_POSITION'], 'altitude_m');

  String? get positionSource =>
      _read<String>(['POSITION', 'AIRBORNE_POSITION', 'AIRBORN_POSITION', 'SURFACE_POSITION'], 'position_source') ??
      _read<String>(['SIGNAL'], 'position_source');

  bool get hasPosition =>
      latitude != null &&
      longitude != null &&
      !(latitude == 0 && longitude == 0);

  // ─────────────────────────────────────────────
  // VELOCITY (computed)
  // ─────────────────────────────────────────────
  double? get groundspeedKmh =>
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'groundspeed_kmh');

  double? get groundspeedKt =>
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'groundspeed_kt');

  double? get headingDeg =>
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'heading_deg') ??
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'track_angle_deg');

  double? get trackAngleDeg =>
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'track_angle_deg') ??
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'heading_deg');

  double? get verticalRateFpm =>
      _read<double>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'vertical_rate_fpm');

  String? get verticalStatus =>
      _read<String>(['VELOCITY', 'AIRBORNE_VELOCITY', 'AIRBORN_VELOCITY'], 'vertical_status');

  // ─────────────────────────────────────────────
  // IDENTIFICATION (AIRCRAFT DB)
  // ─────────────────────────────────────────────
 String? get registration =>
    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'AIRBORNE_POSITION',
      'AIRBORNE_VELOCITY',
      'RESERVED_TC29',
    ], 'registration') ?? 'Unknown registration';

  String? get manufacturerName =>
    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'manufacturerName') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'manufacturername') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'manufacturericao') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'manufacturer') ?? 'Unknown manufacturer';

  String? get model =>
    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'model') ?? 'Unknown model';

  String? get aircraftType =>
    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'typecode_db') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'icaoaircrafttype') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'aircraftType') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'aircraft_type') ?? 'Unknown type';

  String? get operatorName =>
    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'operatorName') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'operatorname') ??

    _read<String>([
      'IDENTIFICATION',
      'OPERATIONAL_STATUS',
      'RESERVED_TC29',
    ], 'operator') ?? 'Unknown operator';

  String? get operatorIcao =>
      _read<String>(['IDENTIFICATION'], 'operatorIcao') ??
      _read<String>(['IDENTIFICATION'], 'operator_icao') ?? 'Unknown operator ICAO';

  String? get serialNumber =>
      _read<String>(['IDENTIFICATION'], 'serialNumber') ??
      _read<String>(['IDENTIFICATION'], 'serialnumber') ?? 'Unknown serial number';

  String? get lineNumber =>
      _read<String>(['IDENTIFICATION'], 'lineNumber') ??
      _read<String>(['IDENTIFICATION'], 'linenumber') ?? 'Unknown line number';

  String? get engines =>
      _read<String>(['IDENTIFICATION'], 'engines') ?? 'Unknown engines';

  String? get built =>
      _read<String>(['IDENTIFICATION'], 'built') ?? 'Unknown built date';

  String? get firstFlightDate =>
      _read<String>(['IDENTIFICATION'], 'firstflightdate') ?? 'Unknown first flight date';

  T? getFieldAs<T>(String type, String key) {
    final v = messagesByType[type]?[key];
    if (v is T) return v;
    if (T == double) return _parseDouble(v) as T?;
    if (T == int) return _parseInt(v) as T?;
    if (T == bool) return _parseBool(v) as T?;
    return null;
  }

  // ─────────────────────────────────────────────
  // SIGNAL QUALITY
  // ─────────────────────────────────────────────
  double? get snrDb {
    final signal = _readDoubleFromPayload(_msgFor(['SIGNAL']));
    if (signal != null) return signal;

    for (final payload in messagesByType.values) {
      final parsed = _readDoubleFromPayload(payload);
      if (parsed != null) return parsed;
    }

    return null;
  }

  bool? get crcValid {
    final signal = _readBoolFromPayload(_msgFor(['SIGNAL']));
    if (signal != null) return signal;

    final position = _readBoolFromPayload(_msgFor(['POSITION']));
    if (position != null) return position;

    for (final payload in messagesByType.values) {
      final parsed = _readBoolFromPayload(payload);
      if (parsed != null) return parsed;
    }

    return null;
  }

  String? get positionSourceSignal =>
      _read<String>(['SIGNAL'], 'position_source');

  // ─────────────────────────────────────────────
  // CONSTRUCTOR
  // ─────────────────────────────────────────────
  AircraftInfo({
    required this.messagesByType,
    required this.icao,
    required this.callsign,
    required this.messageType,
    this.df,
    this.typecode,
    this.shiftIndex,
    this.hexMessage,
    this.capturedAt,
    this.lastUpdate,
  });

  // ─────────────────────────────────────────────
  // FIREBASE → DART FACTORY
  // ─────────────────────────────────────────────
 factory AircraftInfo.fromJson(Map<String, dynamic> j) {

  final messagesByType =
      (j['messages_by_type'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(
              k.toString(),
              Map<String, dynamic>.from(v as Map),
            ),
          ) ??
          <String, Map<String, dynamic>>{};

  // Merge all message data together
  final Map<String, dynamic> merged = {};

  for (final entry in messagesByType.entries) {
    final data = entry.value;

    data.forEach((key, value) {
      if (value != null &&
          value.toString().isNotEmpty &&
          value.toString() != 'null') {
        merged[key] = value;
      }
    });
  }

  // Root fields override nested fields
  j.forEach((key, value) {
    if (value != null) {
      merged[key] = value;
    }
  });

  double? readDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  final resolvedMessageType =
      ((merged['type'] ?? merged['message_type'])
                  ?.toString()
                  .trim()
                  .isNotEmpty ==
              true)
          ? (merged['type'] ?? merged['message_type'])
              .toString()
              .trim()
          : (() {
              const preferredOrder = [
                'AIRBORNE_POSITION',
                'SURFACE_POSITION',
                'AIRBORNE_VELOCITY',
                'IDENTIFICATION',
                'SIGNAL',
                'POSITION',
                'VELOCITY',
              ];

              for (final type in preferredOrder) {
                if (messagesByType.keys.any(
                  (key) => key.toUpperCase() == type,
                )) {
                  return type;
                }
              }

              return messagesByType.keys.isNotEmpty
                  ? messagesByType.keys.first
                  : 'UNKNOWN';
            })();

  return AircraftInfo(
    messagesByType: messagesByType,

    icao: (merged['icao'] ?? 'Unknown').toString(),

    callsign:
        (merged['callsign'] ?? 'N/A').toString(),

    // registration:
    //     merged['registration']?.toString(),

    // manufacturerName:
    //     merged['manufacturername']?.toString(),

    // model:
    //     merged['model']?.toString(),

    // operatorName:
    //     merged['operator']?.toString(),

    // aircraftType:
    //     merged['typecode_db']?.toString(),

    // latitude:
    //     readDouble(merged['latitude']),

    // longitude:
    //     readDouble(merged['longitude']),

    // altitudeFt:
    //     readDouble(merged['altitude_ft']),

    // altitudeM:
    //     readDouble(merged['altitude_m']),

    // groundspeedKmh:
    //     readDouble(merged['groundspeed_kmh']),

    // headingDeg:
    //     readDouble(
    //       merged['track_angle_deg'] ??
    //       merged['heading_deg'],
    //     ),

    // verticalRateFpm:
    //     readDouble(merged['vertical_rate_fpm']),

    // snrDb:
    //     readDouble(merged['snr_db']),

    // crcValid:
    //     merged['crc_valid'] == true,

    // positionSource:
    //     merged['position_source']?.toString(),

    messageType: resolvedMessageType,

    df: merged['df'] as int?,

    typecode: merged['typecode'] as int?,

    shiftIndex: merged['shift_index'] as int?,

    hexMessage:
        merged['hex_message']?.toString(),

    capturedAt:
        merged['captured_at']?.toString(),

    lastUpdate:
        merged['last_update']?.toString(),
  );
}}