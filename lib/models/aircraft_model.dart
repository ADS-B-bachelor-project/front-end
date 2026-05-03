// // lib/models/aircraft_model.dart
// // Data models designed to be backend-agnostic.
// // Swap fromJson/toJson implementations when a real API is available.

// class AircraftInfo {
//   final String macAddress;
//   final String serialNumber;
//   final String operatorId;
//   final String aircraftType;
//   final String flightPurpose;
//   final GpsCoordinate aircraftPosition;
//   final GpsCoordinate pilotPosition;
//   final GpsCoordinate homePosition;
//   final SpeedVector speedXyz;
//   final double altitude;    // meters
//   final double pilotHeight; // meters
//   final List<FlightRecord> previousFlights;

//   const AircraftInfo({
//     required this.macAddress,
//     required this.serialNumber,
//     required this.operatorId,
//     required this.aircraftType,
//     required this.flightPurpose,
//     required this.aircraftPosition,
//     required this.pilotPosition,
//     required this.homePosition,
//     required this.speedXyz,
//     required this.altitude,
//     required this.pilotHeight,
//     required this.previousFlights,
//   });

//   /// Construct from JSON — ready for backend wiring.
//   factory AircraftInfo.fromJson(Map<String, dynamic> json) {
//     return AircraftInfo(
//       macAddress: json['mac_address'] as String? ?? '',
//       serialNumber: json['serial_number'] as String? ?? '',
//       operatorId: json['operator_id'] as String? ?? 'Not Specified',
//       aircraftType: json['aircraft_type'] as String? ?? 'Unknown',
//       flightPurpose: json['flight_purpose'] as String? ?? 'Not specified',
//       aircraftPosition: GpsCoordinate.fromJson(
//           json['aircraft_position'] as Map<String, dynamic>? ?? {}),
//       pilotPosition: GpsCoordinate.fromJson(
//           json['pilot_position'] as Map<String, dynamic>? ?? {}),
//       homePosition: GpsCoordinate.fromJson(
//           json['home_position'] as Map<String, dynamic>? ?? {}),
//       speedXyz: SpeedVector.fromJson(
//           json['speed_xyz'] as Map<String, dynamic>? ?? {}),
//       altitude: (json['altitude'] as num?)?.toDouble() ?? 0.0,
//       pilotHeight: (json['pilot_height'] as num?)?.toDouble() ?? 0.0,
//       previousFlights: (json['previous_flights'] as List<dynamic>? ?? [])
//           .map((e) => FlightRecord.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'mac_address': macAddress,
//         'serial_number': serialNumber,
//         'operator_id': operatorId,
//         'aircraft_type': aircraftType,
//         'flight_purpose': flightPurpose,
//         'aircraft_position': aircraftPosition.toJson(),
//         'pilot_position': pilotPosition.toJson(),
//         'home_position': homePosition.toJson(),
//         'speed_xyz': speedXyz.toJson(),
//         'altitude': altitude,
//         'pilot_height': pilotHeight,
//         'previous_flights': previousFlights.map((e) => e.toJson()).toList(),
//       };
// }

// class GpsCoordinate {
//   final double latitude;
//   final double longitude;

//   const GpsCoordinate({required this.latitude, required this.longitude});

//   factory GpsCoordinate.fromJson(Map<String, dynamic> json) {
//     return GpsCoordinate(
//       latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
//       longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'latitude': latitude,
//         'longitude': longitude,
//       };

//   /// Convert decimal degrees to DMS string, e.g. "9° -16' -11.3426''"
//   String toDmsString() {
//     final latDeg = latitude.truncate();
//     final latMin = ((latitude - latDeg) * 60).truncate();
//     final latSec = ((latitude - latDeg - latMin / 60) * 3600);

//     final lonDeg = longitude.truncate();
//     final lonMin = ((longitude - lonDeg) * 60).truncate();
//     final lonSec = ((longitude - lonDeg - lonMin / 60) * 3600);

//     return '$latDeg° $latMin\' ${latSec.toStringAsFixed(4)}\'\', '
//         '$lonDeg° $lonMin\' ${lonSec.toStringAsFixed(4)}\'\'';
//   }
// }

// class SpeedVector {
//   final double x;
//   final double y;
//   final double z;

//   const SpeedVector({required this.x, required this.y, required this.z});

//   factory SpeedVector.fromJson(Map<String, dynamic> json) {
//     return SpeedVector(
//       x: (json['x'] as num?)?.toDouble() ?? 0.0,
//       y: (json['y'] as num?)?.toDouble() ?? 0.0,
//       z: (json['z'] as num?)?.toDouble() ?? 0.0,
//     );
//   }

//   Map<String, dynamic> toJson() => {'x': x, 'y': y, 'z': z};

//   @override
//   String toString() =>
//       '${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ${z.toStringAsFixed(1)}';
// }

// class FlightRecord {
//   final DateTime timestamp;
//   final String? flightId;

//   const FlightRecord({required this.timestamp, this.flightId});

//   factory FlightRecord.fromJson(Map<String, dynamic> json) {
//     return FlightRecord(
//       timestamp: DateTime.parse(json['timestamp'] as String),
//       flightId: json['flight_id'] as String?,
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'timestamp': timestamp.toIso8601String(),
//         if (flightId != null) 'flight_id': flightId,
//       };
// }

// /// Mock data matching the screenshot values (aircraft replacing drone).
// AircraftInfo get mockAircraftData => AircraftInfo(
//       macAddress: '90:3a:e6:5b:c8:a8',
//       serialNumber: '1588E040445AC004418',
//       operatorId: 'Not Specified',
//       aircraftType: 'Fixed-wing / Airliner',
//       flightPurpose: 'Not specified',
//       aircraftPosition: const GpsCoordinate(
//         latitude: 9.0 - 16.0 / 60 - 11.3426 / 3600,
//         longitude: 47.0 + 12.0 / 60 - 4.6458 / 3600,
//       ),
//       pilotPosition: const GpsCoordinate(
//         latitude: 9.0 - 16.0 / 60 - 11.3214 / 3600,
//         longitude: 47.0 + 12.0 / 60 - 5.1642 / 3600,
//       ),
//       homePosition: const GpsCoordinate(
//         latitude: 9.0 - 16.0 / 60 - 11.1464 / 3600,
//         longitude: 47.0 + 12.0 / 60 - 4.6429 / 3600,
//       ),
//       speedXyz: const SpeedVector(x: 0, y: 0, z: 0),
//       altitude: 7,
//       pilotHeight: 7,
//       previousFlights: [
//         FlightRecord(timestamp: DateTime(2025, 6, 5, 20, 0, 12)),
//       ],
//     );

// lib/models/aircraft_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class AircraftInfo {
  final String macAddress;
  final String serialNumber;
  final String operatorId;
  final String aircraftType;
  final String flightPurpose;
  final GpsCoordinate aircraftPosition;
  final GpsCoordinate pilotPosition;
  final GpsCoordinate homePosition;
  final SpeedVector speedXyz;
  final double altitude;
  final double pilotHeight;
  final List<FlightRecord> previousFlights;

  const AircraftInfo({
    required this.macAddress,
    required this.serialNumber,
    required this.operatorId,
    required this.aircraftType,
    required this.flightPurpose,
    required this.aircraftPosition,
    required this.pilotPosition,
    required this.homePosition,
    required this.speedXyz,
    required this.altitude,
    required this.pilotHeight,
    required this.previousFlights,
  });

  factory AircraftInfo.fromJson(Map<String, dynamic> json) {
    return AircraftInfo(
      macAddress: json['mac_address']?.toString() ?? '',
      serialNumber: json['serial_number']?.toString() ?? '',
      operatorId: json['operator_id']?.toString() ?? 'Not Specified',
      aircraftType: json['aircraft_type']?.toString() ?? 'Unknown',
      flightPurpose: json['flight_purpose']?.toString() ?? 'Not specified',

      aircraftPosition: GpsCoordinate.fromJson(
        _safeMap(json['aircraft_position']),
      ),
      pilotPosition: GpsCoordinate.fromJson(
        _safeMap(json['pilot_position']),
      ),
      homePosition: GpsCoordinate.fromJson(
        _safeMap(json['home_position']),
      ),
      speedXyz: SpeedVector.fromJson(
        _safeMap(json['speed_xyz']),
      ),

      altitude: _toDouble(json['altitude']),
      pilotHeight: _toDouble(json['pilot_height']),

      previousFlights: (json['previous_flights'] as List?)
              ?.map((e) => FlightRecord.fromJson(_safeMap(e)))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'mac_address': macAddress,
        'serial_number': serialNumber,
        'operator_id': operatorId,
        'aircraft_type': aircraftType,
        'flight_purpose': flightPurpose,
        'aircraft_position': aircraftPosition.toJson(),
        'pilot_position': pilotPosition.toJson(),
        'home_position': homePosition.toJson(),
        'speed_xyz': speedXyz.toJson(),
        'altitude': altitude,
        'pilot_height': pilotHeight,
        'previous_flights': previousFlights.map((e) => e.toJson()).toList(),
      };

  /// Helpers
  static Map<String, dynamic> _safeMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return {};
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}




class GpsCoordinate {
  final double latitude;
  final double longitude;

  const GpsCoordinate({
    required this.latitude,
    required this.longitude,
  });

  factory GpsCoordinate.fromJson(Map<String, dynamic> json) {
    return GpsCoordinate(
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };

  String toDmsString() {
    String convert(double value, String pos, String neg) {
      final direction = value >= 0 ? pos : neg;
      final absVal = value.abs();

      final deg = absVal.truncate();
      final minFloat = (absVal - deg) * 60;
      final min = minFloat.truncate();
      final sec = (minFloat - min) * 60;

      return "$deg° $min' ${sec.toStringAsFixed(2)}\" $direction";
    }

    return "${convert(latitude, 'N', 'S')}, ${convert(longitude, 'E', 'W')}";
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}

class FlightRecord {
  final DateTime timestamp;
  final String? flightId;

  const FlightRecord({
    required this.timestamp,
    this.flightId,
  });

  factory FlightRecord.fromJson(Map<String, dynamic> json) {
    final raw = json['timestamp'];

    DateTime parsed;

    if (raw is Timestamp) {
      parsed = raw.toDate(); // ✅ Firestore
    } else if (raw is String) {
      parsed = DateTime.tryParse(raw) ?? DateTime.now(); // ✅ API
    } else {
      parsed = DateTime.now(); // fallback
    }

    return FlightRecord(
      timestamp: parsed,
      flightId: json['flight_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp,
        if (flightId != null) 'flight_id': flightId,
      };
}

class SpeedVector {
  final double x;
  final double y;
  final double z;

  const SpeedVector({
    required this.x,
    required this.y,
    required this.z,
  });

  factory SpeedVector.fromJson(Map<String, dynamic> json) {
    return SpeedVector(
      x: _toDouble(json['x']),
      y: _toDouble(json['y']),
      z: _toDouble(json['z']),
    );
  }

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        'z': z,
      };

  @override
  String toString() =>
      '${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} ${z.toStringAsFixed(1)}';

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}